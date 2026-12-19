# Lifecycle rules for the proxmox_virtual_environment_vm.vms resource, kept in
# their own file so modules/proxmox-vm/main.tf stays under the repository's
# 12 KB per-file size limit. The block moved out of main.tf verbatim; only its
# indentation level changed with the move.
lifecycle {
  create_before_destroy = false
  ignore_changes = [
    initialization[0].user_account[0].password,
    # Run state is the operator's, not terraform's — same rule the container
    # module already applies. `started` is only honoured at create (lifecycle
    # ignores never apply to creation), so a guest declared started = false is
    # born stopped, and afterwards nobody's apply re-powers a guest somebody
    # deliberately shut down, nor stops one they deliberately started. Boot
    # behaviour is declared through on_boot, which is real config.
    started,
    # Cloud-init runs only at first boot; Ansible owns post-boot networking.
    # A VLAN change updates the qemu NIC live but also changes cloud-init
    # ip_config — ignore it so bpg does not rebuild the cloud-init drive
    # (which fails: the ide2 cloud-init disk is not removable on a running VM).
    initialization[0].ip_config,
    # Same failure mode for resolvers: a dns diff (e.g. changing the explicit
    # DNS-server derivation) makes bpg rebuild the non-removable ide2 drive on
    # every running VM — that is what broke the 2026-06-11 full apply. New VMs
    # pick up the dns block at first boot; existing VMs get resolvers via
    # Ansible post-boot.
    initialization[0].dns,
    initialization[0].vendor_data_file_id,
    # A cloned VM re-imported (e.g. after a manual VMID move) reports its
    # `clone` block as a new addition, which is ForceNew — terraform would
    # destroy+recreate a healthy VM. The clone source only matters at first
    # creation, so ignore it: imports and template changes never rebuild a VM.
    clone,
    # The provider never re-imports an existing disk on update (it skips
    # import_from past creation — see bpg/terraform-provider-proxmox#2385),
    # but it does report the imported source back on every read, which
    # would otherwise plan a diff the moment disk_image.url changes (e.g. a
    # new vendor image version) — same failure base_templates.tf's
    # debian_cloudimg template already guards against.
    disk[0].import_from,
  ]

  # A linked clone is copy-on-write off the template's own disk, so the two
  # must share storage — which a template on another node does not. Proxmox
  # rejects the combination far downstream, as a bare HTTP 500 during apply,
  # after the guest has already been half-built. Catch it at plan instead.
  precondition {
    condition = (
      each.value.clone_template == null ||
      each.value.clone_template.node_name == null ||
      each.value.clone_template.node_name == each.value.node_name ||
      each.value.clone_template.full
    )
    error_message = format(
      "VM %s clones from a template on node %s onto node %s with full = false. A linked clone cannot cross nodes; set full = true or put the template on the target node.",
      each.key,
      # coalesce, not try: the attribute is declared optional, so when it is
      # unset it EXISTS and is null. try only catches an error, and reading a
      # declared-but-null attribute is not an error — it hands format a null,
      # which format refuses. The outer try covers clone_template itself
      # being absent, which is a genuine error.
      try(coalesce(each.value.clone_template.node_name, "<none>"), "<none>"),
      each.value.node_name,
    )
  }
}

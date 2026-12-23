# Every guest belongs to one group. The names, the tag format and the refusal of
# any other name live in the shared module; this file only hands it the guests.
module "groups" {
  source = "git::https://github.com/jpe-ansible/homelab-contracts.git//tofu/modules/groups?ref=v5"

  guests = merge(
    { for k, v in local.tier_containers : k => v.group },
    { for k, v in local.tier_vms : k => v.group },
    { (var.splunk_vm_name) = "observability" },
  )
}

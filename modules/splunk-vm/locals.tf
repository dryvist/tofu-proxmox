# The Splunk guest's CPU and disk caps take the shared defaults
# (modules/guest-caps); its NIC cap is opt-in.
module "caps" {
  source = "../guest-caps"
}

locals {
  guest_caps = module.caps.defaults
}

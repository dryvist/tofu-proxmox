# The Splunk guest takes the shared cap defaults (modules/guest-caps), like every
# other guest.
module "caps" {
  source = "../guest-caps"
}

locals {
  guest_caps = module.caps.defaults
}

variable "backblaze_cidrs" {
  description = "IPv4 ranges Backblaze publishes for its services: https://www.backblaze.com/computer-backup/docs/backblaze-ip-addresses"
  type        = list(string)
  default = [
    "45.11.36.0/22",
    "104.153.232.0/21",
    "149.137.128.0/20",
    "153.76.128.0/20",
    "206.190.208.0/21",
    "207.166.148.0/22",
  ]
}

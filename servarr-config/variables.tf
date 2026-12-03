# Runtime endpoints and credentials are read ephemerally from OpenBao by the
# Terrakube job. Only the non-secret path contract is configured here.

variable "openbao_kv_mount" {
  type        = string
  description = "OpenBao KV v2 mount containing the media application contract"
  default     = "secret"
}

variable "openbao_media_path" {
  type        = string
  description = "OpenBao path containing Sonarr, Radarr, and qBittorrent runtime values"
  default     = "apps/media"
}

variable "tv_root_folder" {
  type        = string
  default     = "/data/media/tv"
  description = "Sonarr root folder (unified /data hardlink layout)."
}

variable "movie_root_folder" {
  type        = string
  default     = "/data/media/movies"
  description = "Radarr root folder (unified /data hardlink layout)."
}

variable "tv_kids_root_folder" {
  type        = string
  default     = "/data/media/tv-kids"
  description = "Sonarr root folder for kids series (Plex library Kids TV)."
}

variable "movie_kids_root_folder" {
  type        = string
  default     = "/data/media/movies-kids"
  description = "Radarr root folder for kids movies (Plex library Kids Movies)."
}

variable "movie_4k_root_folder" {
  type        = string
  default     = "/data/media/movies-4k"
  description = "Radarr root folder for hand-picked 4K movies (Plex library 4K Movies)."
}

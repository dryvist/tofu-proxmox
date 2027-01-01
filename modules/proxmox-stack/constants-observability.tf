# Observability stack ports (Grafana/VictoriaMetrics, network diagnosis, and
# host exporters), split out of constants.tf so that file stays under the
# shared _file-size workflow's 12 KB error threshold — same reason
# constants-herdr.tf, constants-web-ui.tf and constants-llm-cpu-scaler.tf
# exist. Merged into pipeline_constants.service_ports in constants.tf, so
# downstream still sees one flat map.
locals {
  observability_ports = {
    # Grafana + VictoriaMetrics observability guest (grafana tag):
    # grafana_web is the Traefik-fronted UI; victoriametrics receives
    # Prometheus remote_write from the pipeline (internal-only).
    grafana_web     = 3000
    victoriametrics = 8428
    # VictoriaMetrics auth proxy, read-only quota route fronted by Traefik.
    vmauth          = 8427
    docs_static_web = 80 # nginx document root on the static file host
    # Network-quality monitoring (Prometheus-native stack — see docs/SMOKEPING.md):
    #   smokeping_web      — SmokePing RRD/CGI UI (optional, fronted by Traefik)
    #   speedtest_exporter — throughput (Mbps) exporter, scraped by Prometheus
    #   smokeping_prober   — SuperQ ICMP/UDP latency-distribution histograms (system of record)
    #   blackbox_exporter  — DNS / HTTP(S) / TLS / TCP probes + reachability SLO
    #   atlas_exporter     — RIPE Atlas outside-in results (external vantage)
    #   irtt               — isochronous UDP RTT/jitter server (real RFC-3393 jitter / MOS)
    #   prometheus_web     — Prometheus UI and query API, a Grafana datasource
    smokeping_web       = 80
    speedtest_exporter  = 9798
    smokeping_prober    = 9374
    blackbox_exporter   = 9115
    atlas_exporter      = 9400
    dcgm_exporter       = 9400
    irtt                = 2112
    prometheus_web      = 9090
    media_json_exporter = 7979
    # node_exporter on the Proxmox hosts (host metrics -> siem Cribl Edge scrape)
    node_exporter = 9100
    # zfs_exporter on the Proxmox hosts (per-dataset ZFS pool/dataset metrics,
    # scraped by the same siem Cribl Edge prometheus input as node_exporter)
    zfs_exporter = 9134
    # Per-uplink network diagnosis (CT netmon-*, mgmt VLAN, Docker-in-LXC): the
    # satellite gRPC exporter scraped by each prober's Telegraf, alongside DOCSIS
    # modem SNMP and native active probes. Pushes to Cribl -> Splunk
    # netmon_metrics index. See docs/NETWORK_DIAGNOSIS.md.
    satellite_exporter = 9817
  }
}

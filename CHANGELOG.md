# Changelog

## [3.119.0](https://github.com/dryvist/tofu-proxmox/compare/v3.118.1...v3.119.0) (2027-01-02)


### Features

* **firewall:** give the LangGraph ports named sources ([#1760](https://github.com/dryvist/tofu-proxmox/issues/1760)) ([9bce6f5](https://github.com/dryvist/tofu-proxmox/commit/9bce6f5f3c5e788cd58df5809ae1bf309a28074c))

## [3.118.1](https://github.com/dryvist/tofu-proxmox/compare/v3.118.0...v3.118.1) (2027-01-02)


### Bug Fixes

* **firewall:** move the Prometheus web port to the guest that serves it ([#1780](https://github.com/dryvist/tofu-proxmox/issues/1780)) ([de9bc43](https://github.com/dryvist/tofu-proxmox/commit/de9bc43c0a12cc323c5371825d147eeb800158b2))

## [3.118.0](https://github.com/dryvist/tofu-proxmox/compare/v3.117.0...v3.118.0) (2027-01-02)


### Features

* **firewall:** declare the rules of the DNS guests ([#1776](https://github.com/dryvist/tofu-proxmox/issues/1776)) ([43f6158](https://github.com/dryvist/tofu-proxmox/commit/43f61584dc3bafcb65927dcb3a5779bb66b67d5c))

## [3.117.0](https://github.com/dryvist/tofu-proxmox/compare/v3.116.0...v3.117.0) (2027-01-01)


### Features

* accept the public router_key_class ([#1419](https://github.com/dryvist/tofu-proxmox/issues/1419)) ([78548b4](https://github.com/dryvist/tofu-proxmox/commit/78548b485baabef0265043872de57d3e02d7fb57))
* accept the public router_key_class and read the class list from the schema ([78548b4](https://github.com/dryvist/tofu-proxmox/commit/78548b485baabef0265043872de57d3e02d7fb57))
* add logical owners to the agent inventory ([#1401](https://github.com/dryvist/tofu-proxmox/issues/1401)) ([e955942](https://github.com/dryvist/tofu-proxmox/commit/e955942fe9411d1daffd05c1de41dbeb9dabce4a))
* add opt-in container migration ([#1330](https://github.com/dryvist/tofu-proxmox/issues/1330)) ([b0bb9f0](https://github.com/dryvist/tofu-proxmox/commit/b0bb9f0debaf6a8de00ffb05b562dcd3e6ff5fbb))
* add Strata to GPU engine selector ([#1332](https://github.com/dryvist/tofu-proxmox/issues/1332)) ([97d4471](https://github.com/dryvist/tofu-proxmox/commit/97d4471bfc8e636c5fda1fb0224c17e6b93df021))
* add YouTrack (OCI) and Leantime guest support ([#1424](https://github.com/dryvist/tofu-proxmox/issues/1424)) ([5667352](https://github.com/dryvist/tofu-proxmox/commit/56673527ba410d37a4c66816ac0be13ed494f6a1))
* **agent:** autonomous zcode run j-f51e9711c66375a9 ([#1482](https://github.com/dryvist/tofu-proxmox/issues/1482)) ([d37174e](https://github.com/dryvist/tofu-proxmox/commit/d37174e4adee199728bb6bfaa6f337473f9f3679))
* **agent:** opencode-local run j-562a866f4c10d3e3 ([6a965d8](https://github.com/dryvist/tofu-proxmox/commit/6a965d853b4a6fefc8d23e6aad23de1f8bb729d0))
* **agents:** accept per-profile Slack report channels on an agent ([#1417](https://github.com/dryvist/tofu-proxmox/issues/1417)) ([17b6d46](https://github.com/dryvist/tofu-proxmox/commit/17b6d46299744708fd11213d3ecbdaf992e2b681))
* **agents:** allow the local router key class ([#1412](https://github.com/dryvist/tofu-proxmox/issues/1412)) ([f7c3e01](https://github.com/dryvist/tofu-proxmox/commit/f7c3e0145796510e0b37157a41b19b9438e133a5))
* **agents:** optional secret_paths on roster entries ([#1667](https://github.com/dryvist/tofu-proxmox/issues/1667)) ([ab277bd](https://github.com/dryvist/tofu-proxmox/commit/ab277bd591efed98b9ca3efe03420e513e3877e5))
* **agents:** publish an A2A endpoint, callers and peers for roster agents that declare A2A ([#1517](https://github.com/dryvist/tofu-proxmox/issues/1517)) ([e3eb7f4](https://github.com/dryvist/tofu-proxmox/commit/e3eb7f445dd77c13577c2c1f31e7a7fb7bd3161e))
* **agent:** zcode run j-5123e53e1c936c4d ([28490e5](https://github.com/dryvist/tofu-proxmox/commit/28490e5093d9301e4de0d90ac0dafea115885984))
* **agent:** zcode run j-8986d5c84de425c6 ([2fad171](https://github.com/dryvist/tofu-proxmox/commit/2fad17122001edc9782e740acf423ce32a455e98))
* **agent:** zcode run j-c86d5bbdd8c9217c ([8669222](https://github.com/dryvist/tofu-proxmox/commit/8669222e1153036eda53533cfdd760cb80638eea))
* **agent:** zcode run j-f51e9711c66375a9 ([d37174e](https://github.com/dryvist/tofu-proxmox/commit/d37174e4adee199728bb6bfaa6f337473f9f3679))
* **ai:** declare the Crawl4AI guest, firewall rule and ingress route ([#1487](https://github.com/dryvist/tofu-proxmox/issues/1487)) ([801f9b5](https://github.com/dryvist/tofu-proxmox/commit/801f9b574643177845b404103b012fdd7ceaa34e))
* allow gated targeted applies ([#1433](https://github.com/dryvist/tofu-proxmox/issues/1433)) ([15de093](https://github.com/dryvist/tofu-proxmox/commit/15de09389454c2fb117a8e209d0790d2531f0bff))
* **cache:** publish the package cache endpoints ([#1463](https://github.com/dryvist/tofu-proxmox/issues/1463)) ([db3620a](https://github.com/dryvist/tofu-proxmox/commit/db3620a017f71ae2e193fe0c3a15f1e81f62b00f))
* **ci:** call the shared agent workflows at v4 ([#1728](https://github.com/dryvist/tofu-proxmox/issues/1728)) ([64c453f](https://github.com/dryvist/tofu-proxmox/commit/64c453f203cb13a85827e05b8cc4ae794f6d5b04))
* **ci:** remove the unused agent jobs ([#1727](https://github.com/dryvist/tofu-proxmox/issues/1727)) ([017c5ce](https://github.com/dryvist/tofu-proxmox/commit/017c5cef3a4f6d953b92d9193517bdfde8360d3f))
* **constants:** publish the media metrics exporter port ([#1466](https://github.com/dryvist/tofu-proxmox/issues/1466)) ([4043dfa](https://github.com/dryvist/tofu-proxmox/commit/4043dfafdae5f7a6c14c4038ed82055e336640c4))
* **containers:** allow an extra VLAN leg at an explicit host number ([#1640](https://github.com/dryvist/tofu-proxmox/issues/1640)) ([0efeca0](https://github.com/dryvist/tofu-proxmox/commit/0efeca058536dc7f6238d7efd2bd2263cf6e59a6))
* **deployment-source:** read deployment.json from a local file, else RustFS ([#1174](https://github.com/dryvist/tofu-proxmox/issues/1174)) ([70ef620](https://github.com/dryvist/tofu-proxmox/commit/70ef620ae6599a1b5212dff86094b59334b2abbb))
* **deployment:** read the desired-state document from OpenBao KV ([#1658](https://github.com/dryvist/tofu-proxmox/issues/1658)) ([6c642f7](https://github.com/dryvist/tofu-proxmox/commit/6c642f7586f0580dd69950d6b7aba880436a0d23))
* expose small-model trial service port ([#1356](https://github.com/dryvist/tofu-proxmox/issues/1356)) ([b51e9d8](https://github.com/dryvist/tofu-proxmox/commit/b51e9d89b53b44897ab09538a7a763cddd7d586a))
* **firecrawl:** declare the page-extraction server container in the example deployment ([#1385](https://github.com/dryvist/tofu-proxmox/issues/1385)) ([104c216](https://github.com/dryvist/tofu-proxmox/commit/104c2165e637ef22baf7cc13090d8ff3b8441286))
* **firewall:** add a dedicated Cribl S2S port for Edge metric events ([#1183](https://github.com/dryvist/tofu-proxmox/issues/1183)) ([80ef478](https://github.com/dryvist/tofu-proxmox/commit/80ef4784df38d6bd1a04a42fdb3eaa2b7ae65458))
* **firewall:** add agent-sandbox VM profile ([bf1568c](https://github.com/dryvist/tofu-proxmox/commit/bf1568c1e557c6a11fb4a5ce4d24eb9dc19133ba))
* **firewall:** add agent-sandbox VM profile ([7d3d576](https://github.com/dryvist/tofu-proxmox/commit/7d3d5763a5cc32a499868fbbcdb5f88deab0c79a))
* **firewall:** add an inbound rule for the next API port ([#1342](https://github.com/dryvist/tofu-proxmox/issues/1342)) ([9f7fe79](https://github.com/dryvist/tofu-proxmox/commit/9f7fe79cad71a33242954496872a755a2f906d53))
* **firewall:** add the Pepper Hermes guest firewall profile ([#1451](https://github.com/dryvist/tofu-proxmox/issues/1451)) ([78ad33d](https://github.com/dryvist/tofu-proxmox/commit/78ad33d678ae64c5e94612ad25995299f869c896))
* **firewall:** add the rules for the web search and page reading services ([#1734](https://github.com/dryvist/tofu-proxmox/issues/1734)) ([5209b74](https://github.com/dryvist/tofu-proxmox/commit/5209b74eb2b24d4ad532773b3ca25d0e9270f7f9))
* **firewall:** admit each specialist-eval guest's platform port ([#1421](https://github.com/dryvist/tofu-proxmox/issues/1421)) ([f8052f2](https://github.com/dryvist/tofu-proxmox/commit/f8052f2274655534c90dd20416152bd7f8397d7c))
* **firewall:** admit the Hermes A2A listener port from internal networks ([#1376](https://github.com/dryvist/tofu-proxmox/issues/1376)) ([6e96db8](https://github.com/dryvist/tofu-proxmox/commit/6e96db883fbd07a66795492d36686c1f86bd77fe))
* **firewall:** admit the zfs_exporter scrape on the Proxmox hosts ([#1480](https://github.com/dryvist/tofu-proxmox/issues/1480)) ([6a965d8](https://github.com/dryvist/tofu-proxmox/commit/6a965d853b4a6fefc8d23e6aad23de1f8bb729d0))
* **firewall:** allow Cribl Stream HEC input ([#1227](https://github.com/dryvist/tofu-proxmox/issues/1227)) ([c490088](https://github.com/dryvist/tofu-proxmox/commit/c490088fa1e54c5da696060d772495f8ca7582fe))
* **firewall:** allow Hatchet web and engine ports ([#1370](https://github.com/dryvist/tofu-proxmox/issues/1370)) ([0c20056](https://github.com/dryvist/tofu-proxmox/commit/0c20056e395ed595641708ad148599cddda043bf))
* **firewall:** allow Orca server port on the Herdr guest ([#1492](https://github.com/dryvist/tofu-proxmox/issues/1492)) ([1d504d1](https://github.com/dryvist/tofu-proxmox/commit/1d504d19e13a3f51de3762f8cd5a2b435e7be576))
* **firewall:** allow package cache clients to reach the image cache ([#1704](https://github.com/dryvist/tofu-proxmox/issues/1704)) ([e6c3439](https://github.com/dryvist/tofu-proxmox/commit/e6c3439a3d561e550a4e13dfa367f959b40926e5))
* **firewall:** allow router to classifier service port ([#1313](https://github.com/dryvist/tofu-proxmox/issues/1313)) ([bcd29e6](https://github.com/dryvist/tofu-proxmox/commit/bcd29e6b42d84b434fe3d0addb770e33e5e7341f))
* **firewall:** allow the pgBackRest exporter scrape on Postgres guests ([#1511](https://github.com/dryvist/tofu-proxmox/issues/1511)) ([8fe37c4](https://github.com/dryvist/tofu-proxmox/commit/8fe37c4ca6afe535a9a0ec464b4400b39e68bd9a))
* **firewall:** allow the Prometheus query API from internal ([#1772](https://github.com/dryvist/tofu-proxmox/issues/1772)) ([f93b44c](https://github.com/dryvist/tofu-proxmox/commit/f93b44c367ab068dd7439f415633fad9378f921e))
* **firewall:** allow the Prometheus scraper to reach Hindsight and agentgateway metrics ([#1189](https://github.com/dryvist/tofu-proxmox/issues/1189)) ([8adfb9a](https://github.com/dryvist/tofu-proxmox/commit/8adfb9a65ceda621f7960b893e426b0c7f0547fb))
* **firewall:** enforce the ingress firewall per guest ([#1771](https://github.com/dryvist/tofu-proxmox/issues/1771)) ([4a8b9b0](https://github.com/dryvist/tofu-proxmox/commit/4a8b9b00701cb7cac90cbf3850bc0038e6ef6831))
* **firewall:** let isolated networks send logs ([#1713](https://github.com/dryvist/tofu-proxmox/issues/1713)) ([c803dd7](https://github.com/dryvist/tofu-proxmox/commit/c803dd793bdb277a416083f86009240365e768d2))
* **firewall:** let only the metrics scraper read the storage exporters on the node ([#1757](https://github.com/dryvist/tofu-proxmox/issues/1757)) ([dabbb19](https://github.com/dryvist/tofu-proxmox/commit/dabbb192b8986ec764012763050dbbbba144f743))
* **firewall:** let the databases reach the offsite backup repository ([#1718](https://github.com/dryvist/tofu-proxmox/issues/1718)) ([10baeb4](https://github.com/dryvist/tofu-proxmox/commit/10baeb4e25ceea2ba952430578fe74175a0d7419))
* **firewall:** let the metrics scraper read the Langfuse queue exporter ([#1752](https://github.com/dryvist/tofu-proxmox/issues/1752)) ([0a4c785](https://github.com/dryvist/tofu-proxmox/commit/0a4c78581565db1e6bcba712f53264304c3b35d5))
* **firewall:** limit what reaches Home Assistant on its device interface ([#1705](https://github.com/dryvist/tofu-proxmox/issues/1705)) ([7676105](https://github.com/dryvist/tofu-proxmox/commit/76761050370a0db5525777f9780d3200600d6112))
* **firewall:** log outbound connections of the GPU serving guests ([#1754](https://github.com/dryvist/tofu-proxmox/issues/1754)) ([207d571](https://github.com/dryvist/tofu-proxmox/commit/207d57169fb96fc06adad9542ae212128da8792e))
* **firewall:** open Immich server, machine-learning and Valkey ports ([#1628](https://github.com/dryvist/tofu-proxmox/issues/1628)) ([897971f](https://github.com/dryvist/tofu-proxmox/commit/897971fd65d9253699f13239f63e07c626173158))
* **firewall:** resolve database consumers in isolated networks ([#1708](https://github.com/dryvist/tofu-proxmox/issues/1708)) ([ee99e31](https://github.com/dryvist/tofu-proxmox/commit/ee99e31ef83359648935e29fb47f44f59c4b54f9))
* **firewall:** scope roster agent access to owned system hosts ([#1290](https://github.com/dryvist/tofu-proxmox/issues/1290)) ([f3bbf11](https://github.com/dryvist/tofu-proxmox/commit/f3bbf114f4ef376ac684c410f8d2bc08cb9a58b1))
* **git-mirror:** route mirror listeners and add guest example ([2d6debc](https://github.com/dryvist/tofu-proxmox/commit/2d6debc85b59f0d3f6a153096e4eeb9c65be2131))
* **git-mirror:** route mirror listeners and add guest example ([#1299](https://github.com/dryvist/tofu-proxmox/issues/1299)) ([9280741](https://github.com/dryvist/tofu-proxmox/commit/9280741d5a3769dad961a689411c4e7d941b1699))
* give roster Hermes guests routes and service firewall ([#1646](https://github.com/dryvist/tofu-proxmox/issues/1646)) ([74fbe7d](https://github.com/dryvist/tofu-proxmox/commit/74fbe7d5da2ff6053282d87875a89e5f9af963cc))
* guard stateful guests with storage declarations ([#1683](https://github.com/dryvist/tofu-proxmox/issues/1683)) ([7cf46ab](https://github.com/dryvist/tofu-proxmox/commit/7cf46ab241e3a0bf9503e66e107ae2e4f21bebe5))
* **guest-caps:** add a reusable critical CPU profile ([#1673](https://github.com/dryvist/tofu-proxmox/issues/1673)) ([5c34d65](https://github.com/dryvist/tofu-proxmox/commit/5c34d65deaa649235fa62dcc11383c8fa372cc2f))
* **guests:** cap every guest and enforce node headroom ([#1653](https://github.com/dryvist/tofu-proxmox/issues/1653)) ([7ca16f7](https://github.com/dryvist/tofu-proxmox/commit/7ca16f733533423013ee5182d42896655f1b1b45))
* **guests:** declare expected average and peak resources per guest ([#1280](https://github.com/dryvist/tofu-proxmox/issues/1280)) ([f163ba0](https://github.com/dryvist/tofu-proxmox/commit/f163ba0ce14b645237af66d54e606313ed0f9601))
* **guests:** name the group of every guest and select by it ([#1725](https://github.com/dryvist/tofu-proxmox/issues/1725)) ([38e9a5b](https://github.com/dryvist/tofu-proxmox/commit/38e9a5b3da39cdfa834fbff0aaa37c279819a8ee))
* **hermes:** per-agent Webapp root route; drop webui, studio, Paperclip ([#1690](https://github.com/dryvist/tofu-proxmox/issues/1690)) ([b50439e](https://github.com/dryvist/tofu-proxmox/commit/b50439e41ded2e3b52f800140f9171f57d320c11))
* **homarr:** generate one ingress route per homarr guest ([#1215](https://github.com/dryvist/tofu-proxmox/issues/1215)) ([561fcaf](https://github.com/dryvist/tofu-proxmox/commit/561fcaffa22b1e47cd2d4152ae743b0781aac371))
* **homelab:** one module call for every state that owns guests ([#1729](https://github.com/dryvist/tofu-proxmox/issues/1729)) ([8f91c15](https://github.com/dryvist/tofu-proxmox/commit/8f91c150ed8e31676de6fb8087f1699e810545e6))
* **imports:** adopt the Splunk VM from a desired-state flag ([#1294](https://github.com/dryvist/tofu-proxmox/issues/1294)) ([d6260f5](https://github.com/dryvist/tofu-proxmox/commit/d6260f581bff3d68d14352baff17c35d04c88f7c))
* **imports:** drive container adoption from a per-container flag ([#1257](https://github.com/dryvist/tofu-proxmox/issues/1257)) ([65e2fd4](https://github.com/dryvist/tofu-proxmox/commit/65e2fd4f541e32e62dc9f5251ec936ab4c06d765))
* **ingress:** add homebox web route and firewall rules ([#1357](https://github.com/dryvist/tofu-proxmox/issues/1357)) ([d8dc4ac](https://github.com/dryvist/tofu-proxmox/commit/d8dc4ac8df450992f2e1a6be076244e8ff84a8e3))
* **ingress:** add Next AI Draw.io service routes ([#1514](https://github.com/dryvist/tofu-proxmox/issues/1514)) ([817b8e4](https://github.com/dryvist/tofu-proxmox/commit/817b8e4805c91c2236cc4758068989c0bc24044e))
* **ingress:** add OpenHands routes and keep ZCode Web on its own sandbox host ([#1470](https://github.com/dryvist/tofu-proxmox/issues/1470)) ([1e5d888](https://github.com/dryvist/tofu-proxmox/commit/1e5d88820228fedced446f6e445588de603a9177))
* **ingress:** add remote-write route and otel route health probe ([#1366](https://github.com/dryvist/tofu-proxmox/issues/1366)) ([f70364f](https://github.com/dryvist/tofu-proxmox/commit/f70364f64beb7f363192ddde1253dfcf854dc817))
* **ingress:** add SSO-gated ZCode Web route ([#1222](https://github.com/dryvist/tofu-proxmox/issues/1222)) ([45ea89d](https://github.com/dryvist/tofu-proxmox/commit/45ea89de88d3af6565aecc60ffa673c6a2bcda20))
* **ingress:** add the hass hostname for Home Assistant ([#1618](https://github.com/dryvist/tofu-proxmox/issues/1618)) ([9d9ca29](https://github.com/dryvist/tofu-proxmox/commit/9d9ca290847d65a634abb99a13980d650f1b2896))
* **ingress:** add the vmauth read-only quota route ([#1485](https://github.com/dryvist/tofu-proxmox/issues/1485)) ([0d990e0](https://github.com/dryvist/tofu-proxmox/commit/0d990e05b9fa447b6b37338f4773101578e303ec))
* **ingress:** bypass Authelia for the Dify machine API paths ([#1426](https://github.com/dryvist/tofu-proxmox/issues/1426)) ([220454e](https://github.com/dryvist/tofu-proxmox/commit/220454eabfcfb15731e4b9f4e93c7c8a6da731f3))
* **ingress:** keep ingress credentials in their own OpenBao namespace ([#1599](https://github.com/dryvist/tofu-proxmox/issues/1599)) ([6b6ae7c](https://github.com/dryvist/tofu-proxmox/commit/6b6ae7c5f0e608e3404ed0bfb1406f4a8332db39))
* **ingress:** pool hatchet routes over docker-ai guests with an h2c engine route ([#1407](https://github.com/dryvist/tofu-proxmox/issues/1407)) ([4d6e778](https://github.com/dryvist/tofu-proxmox/commit/4d6e7784d6830e0f78a1d2ea9ebea5e1f822d0c0))
* **ingress:** pool hatchet routes over docker-ai guests with an h2c engine route ([#1409](https://github.com/dryvist/tofu-proxmox/issues/1409)) ([e2810cc](https://github.com/dryvist/tofu-proxmox/commit/e2810cc8438c2b2dffca3817336d97921ce8310c))
* **ingress:** publish Bambuddy behind single sign-on ([#1664](https://github.com/dryvist/tofu-proxmox/issues/1664)) ([82d3734](https://github.com/dryvist/tofu-proxmox/commit/82d37341a866e2f1b2160ab48dcbfe805075bfdb))
* **ingress:** publish Bambuddy under the short 3d hostname ([#1670](https://github.com/dryvist/tofu-proxmox/issues/1670)) ([5cde19a](https://github.com/dryvist/tofu-proxmox/commit/5cde19ab90b26cc6edd1ab37638764659c6b110f))
* **ingress:** publish every route through one Cloudflare tunnel by default ([#1589](https://github.com/dryvist/tofu-proxmox/issues/1589)) ([d431d3d](https://github.com/dryvist/tofu-proxmox/commit/d431d3dfa39cc8ed349b13546413112f166bc07f))
* **ingress:** publish only routes marked public ([#1711](https://github.com/dryvist/tofu-proxmox/issues/1711)) ([0c00965](https://github.com/dryvist/tofu-proxmox/commit/0c0096575e623cb73acfd152ad7a3672b17d5e3a))
* **ingress:** route pbs to its container when one is declared ([#1378](https://github.com/dryvist/tofu-proxmox/issues/1378)) ([6be3294](https://github.com/dryvist/tofu-proxmox/commit/6be3294857c3b96d6f12de9afeb18f69b213c450))
* **ingress:** route the Cleanuparr web UI ([#1583](https://github.com/dryvist/tofu-proxmox/issues/1583)) ([142e6a4](https://github.com/dryvist/tofu-proxmox/commit/142e6a4ae422d22a6f1207ed479a49fe1c07fd3a))
* **ingress:** support authenticated external backends ([#1391](https://github.com/dryvist/tofu-proxmox/issues/1391)) ([d1119d1](https://github.com/dryvist/tofu-proxmox/commit/d1119d1f8ff66dadeac4cd5c84fa1f03f6d9e29d))
* **inventory:** add per-container ansible_connection and fqdn fields ([#1188](https://github.com/dryvist/tofu-proxmox/issues/1188)) ([7c77b25](https://github.com/dryvist/tofu-proxmox/commit/7c77b25f4e00500b5a819a613397f63c913ae5ed))
* **inventory:** publish each container os_type ([#1603](https://github.com/dryvist/tofu-proxmox/issues/1603)) ([571bca6](https://github.com/dryvist/tofu-proxmox/commit/571bca6582d440605203aa9637a62f6dac91d1de))
* **inventory:** publish guests that another instance owns ([#1730](https://github.com/dryvist/tofu-proxmox/issues/1730)) ([703437f](https://github.com/dryvist/tofu-proxmox/commit/703437f8a0e8302f442f9d4f3cb787823e33166c))
* **inventory:** publish llm_gpu_accelerator per GPU container ([#1502](https://github.com/dryvist/tofu-proxmox/issues/1502)) ([e26be3c](https://github.com/dryvist/tofu-proxmox/commit/e26be3cf4c0036aeb4a5de0f7063092f8486016b))
* **inventory:** publish node capability tags ([3d9f953](https://github.com/dryvist/tofu-proxmox/commit/3d9f953a776ba22fd7a975afa725a64c3f018d9e))
* **inventory:** publish opt-in VLAN subnets as vlan_cidrs ([#1442](https://github.com/dryvist/tofu-proxmox/issues/1442)) ([51f1a98](https://github.com/dryvist/tofu-proxmox/commit/51f1a98bc1f10a06d37951c3d8a7dfadafb1b27d))
* **inventory:** publish shared cache endpoint URLs ([9eab0d2](https://github.com/dryvist/tofu-proxmox/commit/9eab0d2af40d8721e80f9f5484a4e25916d0d579))
* **inventory:** publish shared cache endpoint URLs ([c1cd553](https://github.com/dryvist/tofu-proxmox/commit/c1cd553a52abb72888f1cb0d3401245feded1b54))
* **inventory:** publish storage-backed LXC mount sizes ([#1350](https://github.com/dryvist/tofu-proxmox/issues/1350)) ([25cbc7c](https://github.com/dryvist/tofu-proxmox/commit/25cbc7c7b15d988f87321f5deab180ad898dd1d7))
* **inventory:** publish workstation identities from the deployment ([#1373](https://github.com/dryvist/tofu-proxmox/issues/1373)) ([95fa2f6](https://github.com/dryvist/tofu-proxmox/commit/95fa2f611162c743e644bc9e883fd9d062340c22))
* **llm-fabric:** add the GPU serving port and llm-gpu-small-router tag ([#1380](https://github.com/dryvist/tofu-proxmox/issues/1380)) ([ab6e93a](https://github.com/dryvist/tofu-proxmox/commit/ab6e93ad156a1d4e59cdbbe1fbc1d70256333477))
* **media:** front Lidarr and Audiobookshelf through ingress ([#1576](https://github.com/dryvist/tofu-proxmox/issues/1576)) ([84a8d11](https://github.com/dryvist/tofu-proxmox/commit/84a8d114ab394af3f229004a71b0c4ce2550e76a))
* **naming:** generated hostnames for new containers/VMs ([7e51317](https://github.com/dryvist/tofu-proxmox/commit/7e51317a6b5a5c569cccfe7deb0a50a12901b97f))
* **naming:** re-land generated guest hostnames, declared beats generated ([8a5a9b3](https://github.com/dryvist/tofu-proxmox/commit/8a5a9b3005bdd24abfdbf7995824ec7db780a441))
* **openbao:** accept object-form placement peers with an explicit vm_id ([#1267](https://github.com/dryvist/tofu-proxmox/issues/1267)) ([6b57c05](https://github.com/dryvist/tofu-proxmox/commit/6b57c053ae64852c292ab86a74930c29f76fa011))
* **placement:** enforce guest memory budgets ([#1251](https://github.com/dryvist/tofu-proxmox/issues/1251)) ([c1bd6e0](https://github.com/dryvist/tofu-proxmox/commit/c1bd6e08e6f71f014f769cb724d5a60cb61e6c13))
* **placement:** refuse a guest on a node of a different CPU vendor ([#1398](https://github.com/dryvist/tofu-proxmox/issues/1398)) ([a98f2aa](https://github.com/dryvist/tofu-proxmox/commit/a98f2aa3581bfb2b59ad1355a0cdeeb356332b02))
* **placement:** reject busy guests on hard-disk pools ([#1699](https://github.com/dryvist/tofu-proxmox/issues/1699)) ([7b8d070](https://github.com/dryvist/tofu-proxmox/commit/7b8d070ec62532732b123843d995d7f06ca8b39c))
* **proxmox-stack:** add a per-agent trust_tier to the agent roster ([#1368](https://github.com/dryvist/tofu-proxmox/issues/1368)) ([94e6985](https://github.com/dryvist/tofu-proxmox/commit/94e6985027bcce7af72db0b55f37e50710418883))
* **proxmox-stack:** add a source class to owned Splunk ingress routes ([22ee513](https://github.com/dryvist/tofu-proxmox/commit/22ee51319ff8b7f1fb3242c77e6de2d39b24751e))
* **proxmox-stack:** add a source class to owned Splunk ingress routes ([#1291](https://github.com/dryvist/tofu-proxmox/issues/1291)) ([4d3edda](https://github.com/dryvist/tofu-proxmox/commit/4d3edda11ecc1f0b72f9a341b07e4c9184c1549e))
* **proxmox-stack:** add Hatchet service ports and web route ([#1363](https://github.com/dryvist/tofu-proxmox/issues/1363)) ([04294fd](https://github.com/dryvist/tofu-proxmox/commit/04294fd7d683de80ef797a9ce4568079b214c60a))
* **proxmox-stack:** add per-VLAN ingress legs and publish per-VLAN VIPs ([#1591](https://github.com/dryvist/tofu-proxmox/issues/1591)) ([f2cb68d](https://github.com/dryvist/tofu-proxmox/commit/f2cb68da3561ec669ba8908df02021182e9f25db))
* **proxmox-stack:** add the hermes-isolated container tag ([#1507](https://github.com/dryvist/tofu-proxmox/issues/1507)) ([4c6e25c](https://github.com/dryvist/tofu-proxmox/commit/4c6e25cc1f1af645f3305655adafdcf375869ce9))
* **proxmox-stack:** add the icon server guest and its route ([#1761](https://github.com/dryvist/tofu-proxmox/issues/1761)) ([40265c4](https://github.com/dryvist/tofu-proxmox/commit/40265c4d66af3d7bc4504e22f5b7576a6b8cae34))
* **proxmox-stack:** add the optional container agent roster and publish agents ([#1288](https://github.com/dryvist/tofu-proxmox/issues/1288)) ([1209dbd](https://github.com/dryvist/tofu-proxmox/commit/1209dbd934fa56cda207278c20e76be76714a4a7))
* **proxmox-stack:** add youtrack (OCI image) and leantime guests ([5667352](https://github.com/dryvist/tofu-proxmox/commit/56673527ba410d37a4c66816ac0be13ed494f6a1))
* **proxmox-stack:** allow one llm-gpu-classify guest per GPU node ([#1309](https://github.com/dryvist/tofu-proxmox/issues/1309)) ([1999976](https://github.com/dryvist/tofu-proxmox/commit/19999765ae73c6aaf69219fd23a172f4089bb87e))
* **proxmox-stack:** declare the Phoenix database exporter service port ([#1321](https://github.com/dryvist/tofu-proxmox/issues/1321)) ([6bd8999](https://github.com/dryvist/tofu-proxmox/commit/6bd89998337a933e154a901764243aca0d817dd8))
* **proxmox-stack:** enforce one GPU passthrough container per node ([#1292](https://github.com/dryvist/tofu-proxmox/issues/1292)) ([6c5bb5a](https://github.com/dryvist/tofu-proxmox/commit/6c5bb5ade71a9943c8665bfb3d1ae6f821319b32))
* **proxmox-stack:** name GPU guests by role and add a pinned small GPU guest ([#1296](https://github.com/dryvist/tofu-proxmox/issues/1296)) ([e9d381c](https://github.com/dryvist/tofu-proxmox/commit/e9d381ce64ee8495e4262a35fcfbd706ce712e73))
* **proxmox-stack:** publish a reviewed SSH host key per node ([#1240](https://github.com/dryvist/tofu-proxmox/issues/1240)) ([575b411](https://github.com/dryvist/tofu-proxmox/commit/575b411307c8157a60b4bbe31c80b9008444b2b2))
* **proxmox-stack:** publish the LLM router probe paths as pipeline constants ([#1318](https://github.com/dryvist/tofu-proxmox/issues/1318)) ([3450ff5](https://github.com/dryvist/tofu-proxmox/commit/3450ff55a36376b8b503d21879fb300597f522fd))
* **proxmox-stack:** publish the models mount's allocation spec ([#1191](https://github.com/dryvist/tofu-proxmox/issues/1191)) ([ac30ffa](https://github.com/dryvist/tofu-proxmox/commit/ac30ffa0c0d04e1448427b01c2c98aecd0e0dd4c))
* **proxmox-stack:** register PVE's native metric server into Cribl ([#1184](https://github.com/dryvist/tofu-proxmox/issues/1184)) ([517d8c6](https://github.com/dryvist/tofu-proxmox/commit/517d8c6e960a058cfb98bc86d9305308a9dc4349))
* **proxmox-stack:** require a replica for critical containers ([#1550](https://github.com/dryvist/tofu-proxmox/issues/1550)) ([8434d39](https://github.com/dryvist/tofu-proxmox/commit/8434d39a5736c04ebf3ba7900026d421b899caa5))
* **proxmox-stack:** require langfuse and clickhouse on one node ([#1293](https://github.com/dryvist/tofu-proxmox/issues/1293)) ([fcd9eb0](https://github.com/dryvist/tofu-proxmox/commit/fcd9eb054f8c7cf6a4510e1eeaf3a801c1cfbeda))
* **proxmox-stack:** scope guests to tiers and gate shared resources ([#1615](https://github.com/dryvist/tofu-proxmox/issues/1615)) ([66a4eee](https://github.com/dryvist/tofu-proxmox/commit/66a4eee0171c3c94d64065fb8e15b6ee85d5afcb))
* **proxmox-stack:** stage OCI app templates as versioned archives ([#1687](https://github.com/dryvist/tofu-proxmox/issues/1687)) ([f8d3034](https://github.com/dryvist/tofu-proxmox/commit/f8d3034f84d1c1a1b93a1cdce7249c790c10a7aa))
* **proxmox-stack:** validate agent owned systems and roster container tags ([#1289](https://github.com/dryvist/tofu-proxmox/issues/1289)) ([38667bf](https://github.com/dryvist/tofu-proxmox/commit/38667bfbc857cf2f8179a437a8909f725dc49b13))
* **proxmox-vm:** boot a VM from an imported vendor disk image ([85e5fde](https://github.com/dryvist/tofu-proxmox/commit/85e5fdefb6d04628948f5f0ef66feb987a82a1b1))
* **proxmox-vm:** optional cpu_units weight per VM ([0c01cf5](https://github.com/dryvist/tofu-proxmox/commit/0c01cf5719d15d4d71f0fae6d403f7c126d05273))
* **proxmox-vm:** optional cpu_units weight per VM ([#1473](https://github.com/dryvist/tofu-proxmox/issues/1473)) ([0c01cf5](https://github.com/dryvist/tofu-proxmox/commit/0c01cf5719d15d4d71f0fae6d403f7c126d05273))
* **proxmox-vm:** support booting a VM from an imported vendor disk image ([bbd9b15](https://github.com/dryvist/tofu-proxmox/commit/bbd9b158bd9b5a0768f0e6bacac7b23d125941d8))
* **proxmox:** add source class attribute to owned Splunk ingress routes ([#1303](https://github.com/dryvist/tofu-proxmox/issues/1303)) ([0f04223](https://github.com/dryvist/tofu-proxmox/commit/0f042237f24c82517d486b3a8300be30eebfb6cb))
* publish cluster ingress identities and workstation profile ([#1213](https://github.com/dryvist/tofu-proxmox/issues/1213)) ([e211606](https://github.com/dryvist/tofu-proxmox/commit/e211606995b819d24f06af3b9a9aa9e2d954059e))
* rename the Ada Lovelace GPU guest to llm-ada-lovelace-6X-16G ([280153f](https://github.com/dryvist/tofu-proxmox/commit/280153f0b4d939b4d2a56a40526e7e4a8561f39d))
* rename the Ada Lovelace GPU guest to llm-ada-lovelace-6X-16G ([72029fa](https://github.com/dryvist/tofu-proxmox/commit/72029fa5fe289ece88151f9fd6d6b4e4c88962b8))
* **roster:** add agent profile fields ([#1677](https://github.com/dryvist/tofu-proxmox/issues/1677)) ([2d78313](https://github.com/dryvist/tofu-proxmox/commit/2d783135eb5bedbe9fa225f1169e8e6473594031))
* **schema:** give every guest a required owning tier ([#1608](https://github.com/dryvist/tofu-proxmox/issues/1608)) ([a4b6610](https://github.com/dryvist/tofu-proxmox/commit/a4b66101498c70f52932d889369b3034ee41c333))
* **schema:** require every guest to say whether it holds growing data ([#1742](https://github.com/dryvist/tofu-proxmox/issues/1742)) ([568608c](https://github.com/dryvist/tofu-proxmox/commit/568608cf29f035b60083966eedbab8095f40f5e5))
* scoped ACME DNS-01 IAM group/policy (flagged off) ([#1214](https://github.com/dryvist/tofu-proxmox/issues/1214)) ([ac1f6db](https://github.com/dryvist/tofu-proxmox/commit/ac1f6dbfeb1639da5bd28820571333e0cf71c1b1))
* **scope:** let one instance own the shared firewall ([#1764](https://github.com/dryvist/tofu-proxmox/issues/1764)) ([a3e8ca4](https://github.com/dryvist/tofu-proxmox/commit/a3e8ca441f68bf173038070e57f033057c443f77))
* **servarr-config:** add kids and 4K root folders ([#1572](https://github.com/dryvist/tofu-proxmox/issues/1572)) ([a9ab1b3](https://github.com/dryvist/tofu-proxmox/commit/a9ab1b35e45da98a3b91fef60378c97425c4f153))
* **serving:** publish active profile and MLX concurrency ([32bc75c](https://github.com/dryvist/tofu-proxmox/commit/32bc75c519be90efb0cc73c8636c54ec3a0112e0))
* **serving:** publish active profile and MLX concurrency ([1ca5a60](https://github.com/dryvist/tofu-proxmox/commit/1ca5a60d795fd394e148c9d350505160bb83701a))
* **stack:** add the fleet board port, ingress route and firewall rule ([#1557](https://github.com/dryvist/tofu-proxmox/issues/1557)) ([6938ea0](https://github.com/dryvist/tofu-proxmox/commit/6938ea0c4575d17a83f760e42fe59c26a4491a24))
* **stack:** publish the task event port and open it on the stream workers ([#1561](https://github.com/dryvist/tofu-proxmox/issues/1561)) ([e2596a0](https://github.com/dryvist/tofu-proxmox/commit/e2596a0578f3b825658e9d0cd92f0b347b5aabe8))
* **stack:** separate explicitly assigned apps guests from shared ownership ([#1643](https://github.com/dryvist/tofu-proxmox/issues/1643)) ([a20ff34](https://github.com/dryvist/tofu-proxmox/commit/a20ff34e327a934db41e0aeb6a1a518e736f66bb))
* **tofu-proxmox:** declare the single-GPU serving guest and its HTTPS name ([#1239](https://github.com/dryvist/tofu-proxmox/issues/1239)) ([2437f6e](https://github.com/dryvist/tofu-proxmox/commit/2437f6eb5251b77139710f2d81a3fa044b0ed9d4))
* **tofu-proxmox:** publish inventory to OpenBao KV ([#1684](https://github.com/dryvist/tofu-proxmox/issues/1684)) ([951bffa](https://github.com/dryvist/tofu-proxmox/commit/951bffa82fb6a6f69c6558ebaca64f3e70f6e71f))
* **tofu-proxmox:** publish model origin mount contract ([#1238](https://github.com/dryvist/tofu-proxmox/issues/1238)) ([7e6a940](https://github.com/dryvist/tofu-proxmox/commit/7e6a9408fadb95e04dd9dcc982816718d937718c))
* **tofu:** add selector-driven GPU engine guests ([eeda2e6](https://github.com/dryvist/tofu-proxmox/commit/eeda2e6207d315f4b9fe7072b8e4fad4cb45ea3c))
* **tofu:** allow catalog database consumers through PostgreSQL firewall ([#1649](https://github.com/dryvist/tofu-proxmox/issues/1649)) ([0923062](https://github.com/dryvist/tofu-proxmox/commit/0923062cd3f6e6c0cc4eff1e1fbcc7fc77bedb76))
* **tofu:** publish model cache and NFS mounts ([#1231](https://github.com/dryvist/tofu-proxmox/issues/1231)) ([16890e1](https://github.com/dryvist/tofu-proxmox/commit/16890e14fcf60dcbc5ce1a029db99564c59af04f))
* **tofu:** rename Ada Lovelace GPU guest references ([0ad6ceb](https://github.com/dryvist/tofu-proxmox/commit/0ad6cebc530c5137bd5f86cef3ac70bf9036895e))
* **tofu:** rename Ada Lovelace GPU guest references ([d175962](https://github.com/dryvist/tofu-proxmox/commit/d1759623165ff20dde37a4a6e67a96a1d100f754))
* **tofu:** rename Blackwell GPU guest references ([8dbef24](https://github.com/dryvist/tofu-proxmox/commit/8dbef2466ec8f7a8a9605a6a0e5c9394476648e0))
* **tofu:** rename Blackwell GPU guest references ([3e7c687](https://github.com/dryvist/tofu-proxmox/commit/3e7c687cd6d05f86431d8f79c12f89428fa96df9))
* **wall:** route, port and firewall for the server-room wall guest ([#1178](https://github.com/dryvist/tofu-proxmox/issues/1178)) ([0f63a0c](https://github.com/dryvist/tofu-proxmox/commit/0f63a0cad225b93de0a00707e5771af32ec43285))


### Bug Fixes

* allow mocked CIDR test fixture in gitleaks ([#1338](https://github.com/dryvist/tofu-proxmox/issues/1338)) ([94ce02e](https://github.com/dryvist/tofu-proxmox/commit/94ce02ea3b06a13a76e2914d6528f44e46c957df))
* allow synthetic CIDR fixture in gitleaks ([94ce02e](https://github.com/dryvist/tofu-proxmox/commit/94ce02ea3b06a13a76e2914d6528f44e46c957df))
* **aws-infra:** add the ACME user to its group with aws_iam_user_group_membership ([#1266](https://github.com/dryvist/tofu-proxmox/issues/1266)) ([3779242](https://github.com/dryvist/tofu-proxmox/commit/3779242136d56b6cd2ab3df6c6a92576478970e0))
* **aws-infra:** give the ACME provider credentials while the flag is off ([#1344](https://github.com/dryvist/tofu-proxmox/issues/1344)) ([31d8165](https://github.com/dryvist/tofu-proxmox/commit/31d8165643bad513f13c282b2fa14436b1e2f240))
* **ci:** grant actions: read to daily run limit callers ([d7d6c8a](https://github.com/dryvist/tofu-proxmox/commit/d7d6c8a4afe1fc1285514cd9540bc7d841b82465))
* **ci:** grant actions: read to daily run limit reusables ([a7adb21](https://github.com/dryvist/tofu-proxmox/commit/a7adb21846c1a16a8eec77898b38fe6e80c686ae))
* **ci:** pass upstream-released event_type to dispatch-consumers ([#1182](https://github.com/dryvist/tofu-proxmox/issues/1182)) ([8a78f38](https://github.com/dryvist/tofu-proxmox/commit/8a78f38a0806812ad2ed40e00205d22c8d43bf43))
* **ci:** run the merge gate on every result ([#1614](https://github.com/dryvist/tofu-proxmox/issues/1614)) ([d259809](https://github.com/dryvist/tofu-proxmox/commit/d259809d4cc3e545089fa879dbe1a8b4dd3365ca))
* **constants:** set serving.llm_concurrency to 16 ([#1483](https://github.com/dryvist/tofu-proxmox/issues/1483)) ([fcaec3b](https://github.com/dryvist/tofu-proxmox/commit/fcaec3b836f8e3bd2ed737ebb5a276092bcddae2))
* **containers:** create NixOS containers after their template downloads ([#1495](https://github.com/dryvist/tofu-proxmox/issues/1495)) ([eb550c5](https://github.com/dryvist/tofu-proxmox/commit/eb550c5f99bda51228ae94a300e42c5bf8cb611b))
* **containers:** document the nixos OS type for NixOS templates ([#1494](https://github.com/dryvist/tofu-proxmox/issues/1494)) ([83a4259](https://github.com/dryvist/tofu-proxmox/commit/83a42596ba6033e89913726482618abb31e1782a))
* **containers:** enforce LiteLLM memory floor ([#1234](https://github.com/dryvist/tofu-proxmox/issues/1234)) ([d97abcd](https://github.com/dryvist/tofu-proxmox/commit/d97abcd3a9d2e94962c75b3e829a50c27c3521ad))
* **docs:** describe the apply that brings merged code live ([#1721](https://github.com/dryvist/tofu-proxmox/issues/1721)) ([32822ac](https://github.com/dryvist/tofu-proxmox/commit/32822ac22a5bb7773dde78c6a3cfb4b10f4de79a))
* **firewall:** allow DCGM exporter scrape on GPU guests ([#1365](https://github.com/dryvist/tofu-proxmox/issues/1365)) ([2545a2b](https://github.com/dryvist/tofu-proxmox/commit/2545a2b10262b0691c401653ed9c426aeacf3c79))
* **firewall:** allow DHCP for every DHCP-first guest set ([#1602](https://github.com/dryvist/tofu-proxmox/issues/1602)) ([a77c708](https://github.com/dryvist/tofu-proxmox/commit/a77c7081a525dcb5d4fc9bde8ea45d520fc9d07f))
* **firewall:** allow outbound HTTPS from Homebox ([#1364](https://github.com/dryvist/tofu-proxmox/issues/1364)) ([3f0dd25](https://github.com/dryvist/tofu-proxmox/commit/3f0dd252362692cb16dad591f8f302810d9c2c8f))
* **firewall:** allow the Cribl S2S frontend in the ai-proxied profile ([#1717](https://github.com/dryvist/tofu-proxmox/issues/1717)) ([d3f4af7](https://github.com/dryvist/tofu-proxmox/commit/d3f4af7aac38537abb8cce75c2a0b950900c2498))
* **firewall:** allow the Prometheus scraper to reach guest node_exporter ([#1190](https://github.com/dryvist/tofu-proxmox/issues/1190)) ([48fb303](https://github.com/dryvist/tofu-proxmox/commit/48fb303ed9f84d4ae4a050dfe318d44007fb96cc))
* **firewall:** allow the Squid proxy guest to reach the package caches ([#1637](https://github.com/dryvist/tofu-proxmox/issues/1637)) ([051bae3](https://github.com/dryvist/tofu-proxmox/commit/051bae3a875157c394135f87243ca81e8268c979))
* **firewall:** attach outbound HTTP to the Crawl4AI guest ([#1491](https://github.com/dryvist/tofu-proxmox/issues/1491)) ([7386dbc](https://github.com/dryvist/tofu-proxmox/commit/7386dbc64a9161bf68b32a6b837b393a358c9cd6))
* **firewall:** bind per-service rules to each container's node ([#1431](https://github.com/dryvist/tofu-proxmox/issues/1431)) ([17ca4f3](https://github.com/dryvist/tofu-proxmox/commit/17ca4f3a061023b9b6f831bc7b0861463b071246))
* **firewall:** give the Crawl4AI guest its own API security group ([#1490](https://github.com/dryvist/tofu-proxmox/issues/1490)) ([d6e73a0](https://github.com/dryvist/tofu-proxmox/commit/d6e73a03a9af5abbce23f5759ea11a956d66ae12))
* **firewall:** keep computed security group names within 18 characters ([#1712](https://github.com/dryvist/tofu-proxmox/issues/1712)) ([99168e2](https://github.com/dryvist/tofu-proxmox/commit/99168e27001f0b2e63cc6d09d54254baae92529f))
* **firewall:** let agent containers reach the package caches ([#1634](https://github.com/dryvist/tofu-proxmox/issues/1634)) ([ebd0330](https://github.com/dryvist/tofu-proxmox/commit/ebd0330412eabd4a1356a8bb9a453567b951e01c))
* **firewall:** let agent-sandbox VMs forward their journal to the syslog pipeline ([#1568](https://github.com/dryvist/tofu-proxmox/issues/1568)) ([622a1b1](https://github.com/dryvist/tofu-proxmox/commit/622a1b122e94da7f4fe8a5733d593e9f50d637da))
* **firewall:** limit the Hatchet engine health port to the ingress hosts ([#1410](https://github.com/dryvist/tofu-proxmox/issues/1410)) ([125bcbd](https://github.com/dryvist/tofu-proxmox/commit/125bcbd55984e2ecb377f20b0c8111b0bde8a3d9))
* **firewall:** package-cache egress covers apt and the agent-sandbox VMs ([#1501](https://github.com/dryvist/tofu-proxmox/issues/1501)) ([c5bfacf](https://github.com/dryvist/tofu-proxmox/commit/c5bfacf1cea5b55b3b9f317a3fa828199049b49b))
* **firewall:** point-to-point Splunk VM rules on the node it runs on ([#1541](https://github.com/dryvist/tofu-proxmox/issues/1541)) ([61f3353](https://github.com/dryvist/tofu-proxmox/commit/61f335322b4e04cef1d0093426f6621990eb2552))
* **firewall:** route Crawl4AI egress through the proxy profile ([#1698](https://github.com/dryvist/tofu-proxmox/issues/1698)) ([65bf26a](https://github.com/dryvist/tofu-proxmox/commit/65bf26a811f1c6cb5d3de4c7e77e2091c1435e6a))
* **firewall:** shorten the agent ingress security group name to the Proxmox limit ([#1631](https://github.com/dryvist/tofu-proxmox/issues/1631)) ([c8c25ec](https://github.com/dryvist/tofu-proxmox/commit/c8c25ecece1bc357e0ebea81bed12009e29ab756))
* **firewall:** source the drawio MCP rule from router VLAN networks ([#1524](https://github.com/dryvist/tofu-proxmox/issues/1524)) ([14be73d](https://github.com/dryvist/tofu-proxmox/commit/14be73dc779c0fdf09b0beac5899315e3f29a639))
* **git-mirror:** tag the example guest managed-secrets ([#1304](https://github.com/dryvist/tofu-proxmox/issues/1304)) ([4ccdff1](https://github.com/dryvist/tofu-proxmox/commit/4ccdff1135993d9335e460d8fffb81f74ee8ab72))
* **ingress:** lift first-header limit on the memory API route ([#1204](https://github.com/dryvist/tofu-proxmox/issues/1204)) ([a54a68a](https://github.com/dryvist/tofu-proxmox/commit/a54a68ae6df985f0407836fca63b956b12fde9e7))
* **ingress:** name the routes dropped for a missing backend ([#1449](https://github.com/dryvist/tofu-proxmox/issues/1449)) ([8886f39](https://github.com/dryvist/tofu-proxmox/commit/8886f398d7795ff7add96e1bcc2297fdba874009))
* **ingress:** remove one unused route ([#1737](https://github.com/dryvist/tofu-proxmox/issues/1737)) ([e76598f](https://github.com/dryvist/tofu-proxmox/commit/e76598fd2e4140a5a29eff0ebf046204b1e0862d))
* **ingress:** remove the unused console route ([#1753](https://github.com/dryvist/tofu-proxmox/issues/1753)) ([ea4d5e9](https://github.com/dryvist/tofu-proxmox/commit/ea4d5e95895cb5642be490632ce86b815f866c78))
* **ingress:** remove two unused routes ([#1736](https://github.com/dryvist/tofu-proxmox/issues/1736)) ([c279214](https://github.com/dryvist/tofu-proxmox/commit/c279214c7c2247d770591c431c56701d3c500938))
* **ingress:** select named gateway failover members ([#1404](https://github.com/dryvist/tofu-proxmox/issues/1404)) ([d6e3a9c](https://github.com/dryvist/tofu-proxmox/commit/d6e3a9c7784f34112b9a9003cd7f25c804fe1746))
* **ingress:** serve Dify without the Authelia gate ([c9864c3](https://github.com/dryvist/tofu-proxmox/commit/c9864c398d98d6100ce8fbedfedb06f4f9d77960))
* **ingress:** serve Langfuse OTLP ingest outside the forwardAuth gate ([#1447](https://github.com/dryvist/tofu-proxmox/issues/1447)) ([404e746](https://github.com/dryvist/tofu-proxmox/commit/404e7467693b314a0a4854eddcb0e6dd1033e337))
* **ingress:** take the Home Assistant routes from external_ingress ([#1735](https://github.com/dryvist/tofu-proxmox/issues/1735)) ([ce63934](https://github.com/dryvist/tofu-proxmox/commit/ce63934cdd32391512969b09e7616a6372972dde))
* **ingress:** update the Dify route ([#1476](https://github.com/dryvist/tofu-proxmox/issues/1476)) ([c9864c3](https://github.com/dryvist/tofu-proxmox/commit/c9864c398d98d6100ce8fbedfedb06f4f9d77960))
* **inventory:** publish Hindsight as enabled ([#1395](https://github.com/dryvist/tofu-proxmox/issues/1395)) ([2868e43](https://github.com/dryvist/tofu-proxmox/commit/2868e430bf63127383ec2e611f30a94c2d949a0c))
* **inventory:** publish shared Hindsight desired state ([4259a8e](https://github.com/dryvist/tofu-proxmox/commit/4259a8e34b0bf7a8dd92fced29ce028880315435))
* **inventory:** publish the Splunk node from splunk_node_name ([c928071](https://github.com/dryvist/tofu-proxmox/commit/c9280711e5f36a91dcfa6a7828fa2d58121f60f2))
* **inventory:** publish the Splunk node from splunk_node_name ([#1295](https://github.com/dryvist/tofu-proxmox/issues/1295)) ([3b74a45](https://github.com/dryvist/tofu-proxmox/commit/3b74a45e6710a5c5ae85412349e12e328b09df02))
* **naming:** keep the ordinal generator key, close the destroy-recreate gap ([e9d03dc](https://github.com/dryvist/tofu-proxmox/commit/e9d03dcf4be871711b1e93658b0b0cfd2cd068f7))
* **naming:** resolve the traefik adoption import dynamically, not by ordinal key ([da22c92](https://github.com/dryvist/tofu-proxmox/commit/da22c928206911598336eeb050210e71f0f2231c))
* **observability:** map LlamaIndex logs to Cribl ([#1226](https://github.com/dryvist/tofu-proxmox/issues/1226)) ([9748cc7](https://github.com/dryvist/tofu-proxmox/commit/9748cc7d9746059720fe653bae76874207d6c292))
* **outputs:** remove the vm_network_info output ([#1353](https://github.com/dryvist/tofu-proxmox/issues/1353)) ([59376d2](https://github.com/dryvist/tofu-proxmox/commit/59376d2de41e1177d80cabfb37018096cc737243))
* **proxmox-container:** keep an OCI app container's entrypoint across updates ([#1430](https://github.com/dryvist/tofu-proxmox/issues/1430)) ([d74fbdc](https://github.com/dryvist/tofu-proxmox/commit/d74fbdc7bd9282123185ec1a6a7bf9936d6e6cb6))
* **proxmox-container:** let the host run DHCP for OCI app containers ([#1428](https://github.com/dryvist/tofu-proxmox/issues/1428)) ([a300baf](https://github.com/dryvist/tofu-proxmox/commit/a300baf74216f109eb67363b33f4e670bff0ed65))
* **proxmox-container:** make the container NIC rate cap opt-in ([#1659](https://github.com/dryvist/tofu-proxmox/issues/1659)) ([25a321b](https://github.com/dryvist/tofu-proxmox/commit/25a321ba2c9a88629ef3cbb14f18a76edff3a0c2))
* **proxmox-container:** publish container_mount_points with one entry per path ([#1220](https://github.com/dryvist/tofu-proxmox/issues/1220)) ([4b8c706](https://github.com/dryvist/tofu-proxmox/commit/4b8c706f49f625dc7d6f08e2eb3452d75031e875))
* **proxmox-stack:** default migration for HA-replicated guests ([#1347](https://github.com/dryvist/tofu-proxmox/issues/1347)) ([bbc6c6b](https://github.com/dryvist/tofu-proxmox/commit/bbc6c6bad83b3419bdcbce237c711ccbf3a9fbb4))
* **proxmox-stack:** exempt the Pepper guest from the Hermes client-tag rule ([#1453](https://github.com/dryvist/tofu-proxmox/issues/1453)) ([d1c870a](https://github.com/dryvist/tofu-proxmox/commit/d1c870af564d3529fde2ae721f803586e0267b20))
* **proxmox-stack:** publish immich ingress without the sso gate ([#1625](https://github.com/dryvist/tofu-proxmox/issues/1625)) ([a599afc](https://github.com/dryvist/tofu-proxmox/commit/a599afcf59b6d683c917f49d548fbb2d4d7d15c6))
* **proxmox-stack:** pull an OCI template only when a container selects it ([#1427](https://github.com/dryvist/tofu-proxmox/issues/1427)) ([e48a4f6](https://github.com/dryvist/tofu-proxmox/commit/e48a4f6f4ca9b79281e29970cb450835f27c0426))
* **proxmox-stack:** treat a dataset quota of none as no quota ([#1548](https://github.com/dryvist/tofu-proxmox/issues/1548)) ([f2c5dde](https://github.com/dryvist/tofu-proxmox/commit/f2c5ddec94d68fc6b02fb429802b4a6689fc7164))
* remove the unused agent job and webhook routes ([#1738](https://github.com/dryvist/tofu-proxmox/issues/1738)) ([5c54f3d](https://github.com/dryvist/tofu-proxmox/commit/5c54f3df50f8db5caccb663b2f2cb6522422af6d))
* **renovate:** pin Terraform providers to locked versions ([#1359](https://github.com/dryvist/tofu-proxmox/issues/1359)) ([43ba4a4](https://github.com/dryvist/tofu-proxmox/commit/43ba4a4fa6ba3c9fcd382c5add6aa7c7abfdf54e))
* **schema:** accept the local router key class for agents ([#1415](https://github.com/dryvist/tofu-proxmox/issues/1415)) ([aead700](https://github.com/dryvist/tofu-proxmox/commit/aead700c50a72032d174dd2823c72b9dfb8cf5c1))
* **splunk-vm:** make the NIC rate cap opt-in ([#1674](https://github.com/dryvist/tofu-proxmox/issues/1674)) ([841da94](https://github.com/dryvist/tofu-proxmox/commit/841da942755fc78819932a7ff68b6728f4ceff0f))
* **ssh:** give new VMs of a split state the SSH CA trust ([#1768](https://github.com/dryvist/tofu-proxmox/issues/1768)) ([8887389](https://github.com/dryvist/tofu-proxmox/commit/8887389c9cfa4e42d14965dacb0178853ac69789))
* **storage:** count dataset storage IDs as usable datastores ([#1382](https://github.com/dryvist/tofu-proxmox/issues/1382)) ([51266db](https://github.com/dryvist/tofu-proxmox/commit/51266db74e7d46e98123354ae83e3bdddac8031f))
* update default Proxmox Debian CT template ([#1360](https://github.com/dryvist/tofu-proxmox/issues/1360)) ([f8f9558](https://github.com/dryvist/tofu-proxmox/commit/f8f95585ffd7a5820e34a06e67db19f20d854877))
* use documentation CIDRs in placement migration test ([#1339](https://github.com/dryvist/tofu-proxmox/issues/1339)) ([024fbfd](https://github.com/dryvist/tofu-proxmox/commit/024fbfdc6f4193a69a4255963332cde2472c842f))

## [3.116.0](https://github.com/dryvist/tofu-proxmox/compare/v3.115.1...v3.116.0) (2027-01-01)


### Features

* **firewall:** enforce the ingress firewall per guest ([#1771](https://github.com/dryvist/tofu-proxmox/issues/1771)) ([4a8b9b0](https://github.com/dryvist/tofu-proxmox/commit/4a8b9b00701cb7cac90cbf3850bc0038e6ef6831))

## [3.115.1](https://github.com/dryvist/tofu-proxmox/compare/v3.115.0...v3.115.1) (2027-01-01)


### Bug Fixes

* **ssh:** give new VMs of a split state the SSH CA trust ([#1768](https://github.com/dryvist/tofu-proxmox/issues/1768)) ([8887389](https://github.com/dryvist/tofu-proxmox/commit/8887389c9cfa4e42d14965dacb0178853ac69789))

## [3.115.0](https://github.com/dryvist/tofu-proxmox/compare/v3.114.0...v3.115.0) (2027-01-01)


### Features

* **scope:** let one instance own the shared firewall ([#1764](https://github.com/dryvist/tofu-proxmox/issues/1764)) ([a3e8ca4](https://github.com/dryvist/tofu-proxmox/commit/a3e8ca441f68bf173038070e57f033057c443f77))

## [3.114.0](https://github.com/dryvist/tofu-proxmox/compare/v3.113.0...v3.114.0) (2026-12-31)


### Features

* **proxmox-stack:** add the icon server guest and its route ([#1761](https://github.com/dryvist/tofu-proxmox/issues/1761)) ([40265c4](https://github.com/dryvist/tofu-proxmox/commit/40265c4d66af3d7bc4504e22f5b7576a6b8cae34))

## [3.113.0](https://github.com/dryvist/tofu-proxmox/compare/v3.112.0...v3.113.0) (2026-12-30)


### Features

* **firewall:** let only the metrics scraper read the storage exporters on the node ([#1757](https://github.com/dryvist/tofu-proxmox/issues/1757)) ([dabbb19](https://github.com/dryvist/tofu-proxmox/commit/dabbb192b8986ec764012763050dbbbba144f743))
* **firewall:** log outbound connections of the GPU serving guests ([#1754](https://github.com/dryvist/tofu-proxmox/issues/1754)) ([207d571](https://github.com/dryvist/tofu-proxmox/commit/207d57169fb96fc06adad9542ae212128da8792e))

## [3.112.0](https://github.com/dryvist/tofu-proxmox/compare/v3.111.0...v3.112.0) (2026-12-29)


### Features

* **firewall:** let the metrics scraper read the Langfuse queue exporter ([#1752](https://github.com/dryvist/tofu-proxmox/issues/1752)) ([0a4c785](https://github.com/dryvist/tofu-proxmox/commit/0a4c78581565db1e6bcba712f53264304c3b35d5))


### Bug Fixes

* **ingress:** remove the unused console route ([#1753](https://github.com/dryvist/tofu-proxmox/issues/1753)) ([ea4d5e9](https://github.com/dryvist/tofu-proxmox/commit/ea4d5e95895cb5642be490632ce86b815f866c78))
* remove the unused agent job and webhook routes ([#1738](https://github.com/dryvist/tofu-proxmox/issues/1738)) ([5c54f3d](https://github.com/dryvist/tofu-proxmox/commit/5c54f3df50f8db5caccb663b2f2cb6522422af6d))

## [3.111.0](https://github.com/dryvist/tofu-proxmox/compare/v3.110.0...v3.111.0) (2026-12-28)


### Features

* **inventory:** publish guests that another instance owns ([#1730](https://github.com/dryvist/tofu-proxmox/issues/1730)) ([703437f](https://github.com/dryvist/tofu-proxmox/commit/703437f8a0e8302f442f9d4f3cb787823e33166c))

## [3.110.0](https://github.com/dryvist/tofu-proxmox/compare/v3.109.0...v3.110.0) (2026-12-28)


### Features

* **homelab:** one module call for every state that owns guests ([#1729](https://github.com/dryvist/tofu-proxmox/issues/1729)) ([8f91c15](https://github.com/dryvist/tofu-proxmox/commit/8f91c150ed8e31676de6fb8087f1699e810545e6))

## [3.109.0](https://github.com/dryvist/tofu-proxmox/compare/v3.108.0...v3.109.0) (2026-12-28)


### Features

* **guests:** name the group of every guest and select by it ([#1725](https://github.com/dryvist/tofu-proxmox/issues/1725)) ([38e9a5b](https://github.com/dryvist/tofu-proxmox/commit/38e9a5b3da39cdfa834fbff0aaa37c279819a8ee))

## [3.108.0](https://github.com/dryvist/tofu-proxmox/compare/v3.107.0...v3.108.0) (2026-12-28)


### Features

* **schema:** require every guest to say whether it holds growing data ([#1742](https://github.com/dryvist/tofu-proxmox/issues/1742)) ([568608c](https://github.com/dryvist/tofu-proxmox/commit/568608cf29f035b60083966eedbab8095f40f5e5))

## [3.107.0](https://github.com/dryvist/tofu-proxmox/compare/v3.106.0...v3.107.0) (2026-12-28)


### Features

* **ci:** call the shared agent workflows at v4 ([#1728](https://github.com/dryvist/tofu-proxmox/issues/1728)) ([64c453f](https://github.com/dryvist/tofu-proxmox/commit/64c453f203cb13a85827e05b8cc4ae794f6d5b04))
* **ci:** remove the unused agent jobs ([#1727](https://github.com/dryvist/tofu-proxmox/issues/1727)) ([017c5ce](https://github.com/dryvist/tofu-proxmox/commit/017c5cef3a4f6d953b92d9193517bdfde8360d3f))
* **firewall:** add the rules for the web search and page reading services ([#1734](https://github.com/dryvist/tofu-proxmox/issues/1734)) ([5209b74](https://github.com/dryvist/tofu-proxmox/commit/5209b74eb2b24d4ad532773b3ca25d0e9270f7f9))
* **firewall:** allow package cache clients to reach the image cache ([#1704](https://github.com/dryvist/tofu-proxmox/issues/1704)) ([e6c3439](https://github.com/dryvist/tofu-proxmox/commit/e6c3439a3d561e550a4e13dfa367f959b40926e5))
* **firewall:** let isolated networks send logs ([#1713](https://github.com/dryvist/tofu-proxmox/issues/1713)) ([c803dd7](https://github.com/dryvist/tofu-proxmox/commit/c803dd793bdb277a416083f86009240365e768d2))
* **firewall:** let the databases reach the offsite backup repository ([#1718](https://github.com/dryvist/tofu-proxmox/issues/1718)) ([10baeb4](https://github.com/dryvist/tofu-proxmox/commit/10baeb4e25ceea2ba952430578fe74175a0d7419))
* **ingress:** publish only routes marked public ([#1711](https://github.com/dryvist/tofu-proxmox/issues/1711)) ([0c00965](https://github.com/dryvist/tofu-proxmox/commit/0c0096575e623cb73acfd152ad7a3672b17d5e3a))


### Bug Fixes

* **docs:** describe the apply that brings merged code live ([#1721](https://github.com/dryvist/tofu-proxmox/issues/1721)) ([32822ac](https://github.com/dryvist/tofu-proxmox/commit/32822ac22a5bb7773dde78c6a3cfb4b10f4de79a))
* **firewall:** allow the Cribl S2S frontend in the ai-proxied profile ([#1717](https://github.com/dryvist/tofu-proxmox/issues/1717)) ([d3f4af7](https://github.com/dryvist/tofu-proxmox/commit/d3f4af7aac38537abb8cce75c2a0b950900c2498))
* **firewall:** keep computed security group names within 18 characters ([#1712](https://github.com/dryvist/tofu-proxmox/issues/1712)) ([99168e2](https://github.com/dryvist/tofu-proxmox/commit/99168e27001f0b2e63cc6d09d54254baae92529f))
* **ingress:** remove one unused route ([#1737](https://github.com/dryvist/tofu-proxmox/issues/1737)) ([e76598f](https://github.com/dryvist/tofu-proxmox/commit/e76598fd2e4140a5a29eff0ebf046204b1e0862d))
* **ingress:** remove two unused routes ([#1736](https://github.com/dryvist/tofu-proxmox/issues/1736)) ([c279214](https://github.com/dryvist/tofu-proxmox/commit/c279214c7c2247d770591c431c56701d3c500938))
* **ingress:** take the Home Assistant routes from external_ingress ([#1735](https://github.com/dryvist/tofu-proxmox/issues/1735)) ([ce63934](https://github.com/dryvist/tofu-proxmox/commit/ce63934cdd32391512969b09e7616a6372972dde))

## [3.106.0](https://github.com/dryvist/tofu-proxmox/compare/v3.105.0...v3.106.0) (2026-12-22)


### Features

* **firewall:** resolve database consumers in isolated networks ([#1708](https://github.com/dryvist/tofu-proxmox/issues/1708)) ([ee99e31](https://github.com/dryvist/tofu-proxmox/commit/ee99e31ef83359648935e29fb47f44f59c4b54f9))

## [3.105.0](https://github.com/dryvist/tofu-proxmox/compare/v3.104.0...v3.105.0) (2026-12-22)


### Features

* **firewall:** limit what reaches Home Assistant on its device interface ([#1705](https://github.com/dryvist/tofu-proxmox/issues/1705)) ([7676105](https://github.com/dryvist/tofu-proxmox/commit/76761050370a0db5525777f9780d3200600d6112))

## [3.104.0](https://github.com/dryvist/tofu-proxmox/compare/v3.103.1...v3.104.0) (2026-12-22)


### Features

* **placement:** reject busy guests on hard-disk pools ([#1699](https://github.com/dryvist/tofu-proxmox/issues/1699)) ([7b8d070](https://github.com/dryvist/tofu-proxmox/commit/7b8d070ec62532732b123843d995d7f06ca8b39c))

## [3.103.1](https://github.com/dryvist/tofu-proxmox/compare/v3.103.0...v3.103.1) (2026-12-22)


### Bug Fixes

* **firewall:** route Crawl4AI egress through the proxy profile ([#1698](https://github.com/dryvist/tofu-proxmox/issues/1698)) ([65bf26a](https://github.com/dryvist/tofu-proxmox/commit/65bf26a811f1c6cb5d3de4c7e77e2091c1435e6a))

## [3.103.0](https://github.com/dryvist/tofu-proxmox/compare/v3.102.0...v3.103.0) (2026-12-20)


### Features

* **hermes:** per-agent Webapp root route; drop webui, studio, Paperclip ([#1690](https://github.com/dryvist/tofu-proxmox/issues/1690)) ([b50439e](https://github.com/dryvist/tofu-proxmox/commit/b50439e41ded2e3b52f800140f9171f57d320c11))

## [3.102.0](https://github.com/dryvist/tofu-proxmox/compare/v3.101.0...v3.102.0) (2026-12-20)


### Features

* **tofu-proxmox:** publish inventory to OpenBao KV ([#1684](https://github.com/dryvist/tofu-proxmox/issues/1684)) ([951bffa](https://github.com/dryvist/tofu-proxmox/commit/951bffa82fb6a6f69c6558ebaca64f3e70f6e71f))

## [3.101.0](https://github.com/dryvist/tofu-proxmox/compare/v3.100.0...v3.101.0) (2026-12-20)


### Features

* **proxmox-stack:** stage OCI app templates as versioned archives ([#1687](https://github.com/dryvist/tofu-proxmox/issues/1687)) ([f8d3034](https://github.com/dryvist/tofu-proxmox/commit/f8d3034f84d1c1a1b93a1cdce7249c790c10a7aa))

## [3.100.0](https://github.com/dryvist/tofu-proxmox/compare/v3.99.0...v3.100.0) (2026-12-20)


### Features

* guard stateful guests with storage declarations ([#1683](https://github.com/dryvist/tofu-proxmox/issues/1683)) ([7cf46ab](https://github.com/dryvist/tofu-proxmox/commit/7cf46ab241e3a0bf9503e66e107ae2e4f21bebe5))

## [3.99.0](https://github.com/dryvist/tofu-proxmox/compare/v3.98.0...v3.99.0) (2026-12-20)


### Features

* **guest-caps:** add a reusable critical CPU profile ([#1673](https://github.com/dryvist/tofu-proxmox/issues/1673)) ([5c34d65](https://github.com/dryvist/tofu-proxmox/commit/5c34d65deaa649235fa62dcc11383c8fa372cc2f))

## [3.98.0](https://github.com/dryvist/tofu-proxmox/compare/v3.97.1...v3.98.0) (2026-12-20)


### Features

* **roster:** add agent profile fields ([#1677](https://github.com/dryvist/tofu-proxmox/issues/1677)) ([2d78313](https://github.com/dryvist/tofu-proxmox/commit/2d783135eb5bedbe9fa225f1169e8e6473594031))

## [3.97.1](https://github.com/dryvist/tofu-proxmox/compare/v3.97.0...v3.97.1) (2026-12-19)


### Bug Fixes

* **splunk-vm:** make the NIC rate cap opt-in ([#1674](https://github.com/dryvist/tofu-proxmox/issues/1674)) ([841da94](https://github.com/dryvist/tofu-proxmox/commit/841da942755fc78819932a7ff68b6728f4ceff0f))

## [3.97.0](https://github.com/dryvist/tofu-proxmox/compare/v3.96.0...v3.97.0) (2026-12-19)


### Features

* **ingress:** publish Bambuddy under the short 3d hostname ([#1670](https://github.com/dryvist/tofu-proxmox/issues/1670)) ([5cde19a](https://github.com/dryvist/tofu-proxmox/commit/5cde19ab90b26cc6edd1ab37638764659c6b110f))

## [3.96.0](https://github.com/dryvist/tofu-proxmox/compare/v3.95.0...v3.96.0) (2026-12-19)


### Features

* **agents:** optional secret_paths on roster entries ([#1667](https://github.com/dryvist/tofu-proxmox/issues/1667)) ([ab277bd](https://github.com/dryvist/tofu-proxmox/commit/ab277bd591efed98b9ca3efe03420e513e3877e5))

## [3.95.0](https://github.com/dryvist/tofu-proxmox/compare/v3.94.1...v3.95.0) (2026-12-19)


### Features

* **ingress:** publish Bambuddy behind single sign-on ([#1664](https://github.com/dryvist/tofu-proxmox/issues/1664)) ([82d3734](https://github.com/dryvist/tofu-proxmox/commit/82d37341a866e2f1b2160ab48dcbfe805075bfdb))

## [3.94.1](https://github.com/dryvist/tofu-proxmox/compare/v3.94.0...v3.94.1) (2026-12-19)


### Bug Fixes

* **proxmox-container:** make the container NIC rate cap opt-in ([#1659](https://github.com/dryvist/tofu-proxmox/issues/1659)) ([25a321b](https://github.com/dryvist/tofu-proxmox/commit/25a321ba2c9a88629ef3cbb14f18a76edff3a0c2))

## [3.94.0](https://github.com/dryvist/tofu-proxmox/compare/v3.93.0...v3.94.0) (2026-12-19)


### Features

* **deployment:** read the desired-state document from OpenBao KV ([#1658](https://github.com/dryvist/tofu-proxmox/issues/1658)) ([6c642f7](https://github.com/dryvist/tofu-proxmox/commit/6c642f7586f0580dd69950d6b7aba880436a0d23))

## [3.93.0](https://github.com/dryvist/tofu-proxmox/compare/v3.92.0...v3.93.0) (2026-12-19)


### Features

* **guests:** cap every guest and enforce node headroom ([#1653](https://github.com/dryvist/tofu-proxmox/issues/1653)) ([7ca16f7](https://github.com/dryvist/tofu-proxmox/commit/7ca16f733533423013ee5182d42896655f1b1b45))

## [3.92.0](https://github.com/dryvist/tofu-proxmox/compare/v3.91.0...v3.92.0) (2026-12-19)


### Features

* **tofu:** allow catalog database consumers through PostgreSQL firewall ([#1649](https://github.com/dryvist/tofu-proxmox/issues/1649)) ([0923062](https://github.com/dryvist/tofu-proxmox/commit/0923062cd3f6e6c0cc4eff1e1fbcc7fc77bedb76))

## [3.91.0](https://github.com/dryvist/tofu-proxmox/compare/v3.90.0...v3.91.0) (2026-12-18)


### Features

* give roster Hermes guests routes and service firewall ([#1646](https://github.com/dryvist/tofu-proxmox/issues/1646)) ([74fbe7d](https://github.com/dryvist/tofu-proxmox/commit/74fbe7d5da2ff6053282d87875a89e5f9af963cc))

## [3.90.0](https://github.com/dryvist/tofu-proxmox/compare/v3.89.0...v3.90.0) (2026-12-17)


### Features

* **stack:** separate explicitly assigned apps guests from shared ownership ([#1643](https://github.com/dryvist/tofu-proxmox/issues/1643)) ([a20ff34](https://github.com/dryvist/tofu-proxmox/commit/a20ff34e327a934db41e0aeb6a1a518e736f66bb))

## [3.89.0](https://github.com/dryvist/tofu-proxmox/compare/v3.88.3...v3.89.0) (2026-12-14)


### Features

* **containers:** allow an extra VLAN leg at an explicit host number ([#1640](https://github.com/dryvist/tofu-proxmox/issues/1640)) ([0efeca0](https://github.com/dryvist/tofu-proxmox/commit/0efeca058536dc7f6238d7efd2bd2263cf6e59a6))

## [3.88.3](https://github.com/dryvist/tofu-proxmox/compare/v3.88.2...v3.88.3) (2026-12-14)


### Bug Fixes

* **firewall:** allow the Squid proxy guest to reach the package caches ([#1637](https://github.com/dryvist/tofu-proxmox/issues/1637)) ([051bae3](https://github.com/dryvist/tofu-proxmox/commit/051bae3a875157c394135f87243ca81e8268c979))

## [3.88.2](https://github.com/dryvist/tofu-proxmox/compare/v3.88.1...v3.88.2) (2026-12-14)


### Bug Fixes

* **firewall:** let agent containers reach the package caches ([#1634](https://github.com/dryvist/tofu-proxmox/issues/1634)) ([ebd0330](https://github.com/dryvist/tofu-proxmox/commit/ebd0330412eabd4a1356a8bb9a453567b951e01c))

## [3.88.1](https://github.com/dryvist/tofu-proxmox/compare/v3.88.0...v3.88.1) (2026-12-14)


### Bug Fixes

* **firewall:** shorten the agent ingress security group name to the Proxmox limit ([#1631](https://github.com/dryvist/tofu-proxmox/issues/1631)) ([c8c25ec](https://github.com/dryvist/tofu-proxmox/commit/c8c25ecece1bc357e0ebea81bed12009e29ab756))

## [3.88.0](https://github.com/dryvist/tofu-proxmox/compare/v3.87.1...v3.88.0) (2026-12-14)


### Features

* **firewall:** open Immich server, machine-learning and Valkey ports ([#1628](https://github.com/dryvist/tofu-proxmox/issues/1628)) ([897971f](https://github.com/dryvist/tofu-proxmox/commit/897971fd65d9253699f13239f63e07c626173158))

## [3.87.1](https://github.com/dryvist/tofu-proxmox/compare/v3.87.0...v3.87.1) (2026-12-14)


### Bug Fixes

* **proxmox-stack:** publish immich ingress without the sso gate ([#1625](https://github.com/dryvist/tofu-proxmox/issues/1625)) ([a599afc](https://github.com/dryvist/tofu-proxmox/commit/a599afcf59b6d683c917f49d548fbb2d4d7d15c6))

## [3.87.0](https://github.com/dryvist/tofu-proxmox/compare/v3.86.0...v3.87.0) (2026-12-13)


### Features

* **ingress:** add the hass hostname for Home Assistant ([#1618](https://github.com/dryvist/tofu-proxmox/issues/1618)) ([9d9ca29](https://github.com/dryvist/tofu-proxmox/commit/9d9ca290847d65a634abb99a13980d650f1b2896))
* **proxmox-stack:** scope guests to tiers and gate shared resources ([#1615](https://github.com/dryvist/tofu-proxmox/issues/1615)) ([66a4eee](https://github.com/dryvist/tofu-proxmox/commit/66a4eee0171c3c94d64065fb8e15b6ee85d5afcb))


### Bug Fixes

* **ci:** run the merge gate on every result ([#1614](https://github.com/dryvist/tofu-proxmox/issues/1614)) ([d259809](https://github.com/dryvist/tofu-proxmox/commit/d259809d4cc3e545089fa879dbe1a8b4dd3365ca))

## [3.86.0](https://github.com/dryvist/tofu-proxmox/compare/v3.85.0...v3.86.0) (2026-12-12)


### Features

* **schema:** give every guest a required owning tier ([#1608](https://github.com/dryvist/tofu-proxmox/issues/1608)) ([a4b6610](https://github.com/dryvist/tofu-proxmox/commit/a4b66101498c70f52932d889369b3034ee41c333))

## [3.85.0](https://github.com/dryvist/tofu-proxmox/compare/v3.84.0...v3.85.0) (2026-12-11)


### Features

* **inventory:** publish each container os_type ([#1603](https://github.com/dryvist/tofu-proxmox/issues/1603)) ([571bca6](https://github.com/dryvist/tofu-proxmox/commit/571bca6582d440605203aa9637a62f6dac91d1de))


### Bug Fixes

* **firewall:** allow DHCP for every DHCP-first guest set ([#1602](https://github.com/dryvist/tofu-proxmox/issues/1602)) ([a77c708](https://github.com/dryvist/tofu-proxmox/commit/a77c7081a525dcb5d4fc9bde8ea45d520fc9d07f))

## [3.84.0](https://github.com/dryvist/tofu-proxmox/compare/v3.83.0...v3.84.0) (2026-12-09)


### Features

* **ingress:** keep ingress credentials in their own OpenBao namespace ([#1599](https://github.com/dryvist/tofu-proxmox/issues/1599)) ([6b6ae7c](https://github.com/dryvist/tofu-proxmox/commit/6b6ae7c5f0e608e3404ed0bfb1406f4a8332db39))

## [3.83.0](https://github.com/dryvist/tofu-proxmox/compare/v3.82.0...v3.83.0) (2026-12-07)


### Features

* **ingress:** publish every route through one Cloudflare tunnel by default ([#1589](https://github.com/dryvist/tofu-proxmox/issues/1589)) ([d431d3d](https://github.com/dryvist/tofu-proxmox/commit/d431d3dfa39cc8ed349b13546413112f166bc07f))

## [3.82.0](https://github.com/dryvist/tofu-proxmox/compare/v3.81.0...v3.82.0) (2026-12-06)


### Features

* **proxmox-stack:** add per-VLAN ingress legs and publish per-VLAN VIPs ([#1591](https://github.com/dryvist/tofu-proxmox/issues/1591)) ([f2cb68d](https://github.com/dryvist/tofu-proxmox/commit/f2cb68da3561ec669ba8908df02021182e9f25db))

## [3.81.0](https://github.com/dryvist/tofu-proxmox/compare/v3.80.0...v3.81.0) (2026-12-06)


### Features

* **ingress:** route the Cleanuparr web UI ([#1583](https://github.com/dryvist/tofu-proxmox/issues/1583)) ([142e6a4](https://github.com/dryvist/tofu-proxmox/commit/142e6a4ae422d22a6f1207ed479a49fe1c07fd3a))

## [3.80.0](https://github.com/dryvist/tofu-proxmox/compare/v3.79.0...v3.80.0) (2026-12-04)


### Features

* **media:** front Lidarr and Audiobookshelf through ingress ([#1576](https://github.com/dryvist/tofu-proxmox/issues/1576)) ([84a8d11](https://github.com/dryvist/tofu-proxmox/commit/84a8d114ab394af3f229004a71b0c4ce2550e76a))

## [3.79.0](https://github.com/dryvist/tofu-proxmox/compare/v3.78.1...v3.79.0) (2026-12-03)


### Features

* **servarr-config:** add kids and 4K root folders ([#1572](https://github.com/dryvist/tofu-proxmox/issues/1572)) ([a9ab1b3](https://github.com/dryvist/tofu-proxmox/commit/a9ab1b35e45da98a3b91fef60378c97425c4f153))

## [3.78.1](https://github.com/dryvist/tofu-proxmox/compare/v3.78.0...v3.78.1) (2026-11-30)


### Bug Fixes

* **firewall:** let agent-sandbox VMs forward their journal to the syslog pipeline ([#1568](https://github.com/dryvist/tofu-proxmox/issues/1568)) ([622a1b1](https://github.com/dryvist/tofu-proxmox/commit/622a1b122e94da7f4fe8a5733d593e9f50d637da))

## [3.78.0](https://github.com/dryvist/tofu-proxmox/compare/v3.77.0...v3.78.0) (2026-11-28)


### Features

* **stack:** publish the task event port and open it on the stream workers ([#1561](https://github.com/dryvist/tofu-proxmox/issues/1561)) ([e2596a0](https://github.com/dryvist/tofu-proxmox/commit/e2596a0578f3b825658e9d0cd92f0b347b5aabe8))

## [3.77.0](https://github.com/dryvist/tofu-proxmox/compare/v3.76.0...v3.77.0) (2026-11-28)


### Features

* **stack:** add the fleet board port, ingress route and firewall rule ([#1557](https://github.com/dryvist/tofu-proxmox/issues/1557)) ([6938ea0](https://github.com/dryvist/tofu-proxmox/commit/6938ea0c4575d17a83f760e42fe59c26a4491a24))

## [3.76.0](https://github.com/dryvist/tofu-proxmox/compare/v3.75.1...v3.76.0) (2026-11-27)


### Features

* **proxmox-stack:** require a replica for critical containers ([#1550](https://github.com/dryvist/tofu-proxmox/issues/1550)) ([8434d39](https://github.com/dryvist/tofu-proxmox/commit/8434d39a5736c04ebf3ba7900026d421b899caa5))

## [3.75.1](https://github.com/dryvist/tofu-proxmox/compare/v3.75.0...v3.75.1) (2026-11-27)


### Bug Fixes

* **proxmox-stack:** treat a dataset quota of none as no quota ([#1548](https://github.com/dryvist/tofu-proxmox/issues/1548)) ([f2c5dde](https://github.com/dryvist/tofu-proxmox/commit/f2c5ddec94d68fc6b02fb429802b4a6689fc7164))

## [3.75.0](https://github.com/dryvist/tofu-proxmox/compare/v3.74.2...v3.75.0) (2026-11-27)


### Features

* **agent:** zcode run j-5123e53e1c936c4d ([28490e5](https://github.com/dryvist/tofu-proxmox/commit/28490e5093d9301e4de0d90ac0dafea115885984))

## [3.74.2](https://github.com/dryvist/tofu-proxmox/compare/v3.74.1...v3.74.2) (2026-11-27)


### Bug Fixes

* **firewall:** point-to-point Splunk VM rules on the node it runs on ([#1541](https://github.com/dryvist/tofu-proxmox/issues/1541)) ([61f3353](https://github.com/dryvist/tofu-proxmox/commit/61f335322b4e04cef1d0093426f6621990eb2552))

## [3.74.1](https://github.com/dryvist/tofu-proxmox/compare/v3.74.0...v3.74.1) (2026-11-21)


### Bug Fixes

* **firewall:** source the drawio MCP rule from router VLAN networks ([#1524](https://github.com/dryvist/tofu-proxmox/issues/1524)) ([14be73d](https://github.com/dryvist/tofu-proxmox/commit/14be73dc779c0fdf09b0beac5899315e3f29a639))

## [3.74.0](https://github.com/dryvist/tofu-proxmox/compare/v3.73.0...v3.74.0) (2026-11-20)


### Features

* **agents:** publish an A2A endpoint, callers and peers for roster agents that declare A2A ([#1517](https://github.com/dryvist/tofu-proxmox/issues/1517)) ([e3eb7f4](https://github.com/dryvist/tofu-proxmox/commit/e3eb7f445dd77c13577c2c1f31e7a7fb7bd3161e))
* **ingress:** add Next AI Draw.io service routes ([#1514](https://github.com/dryvist/tofu-proxmox/issues/1514)) ([817b8e4](https://github.com/dryvist/tofu-proxmox/commit/817b8e4805c91c2236cc4758068989c0bc24044e))

## [3.73.0](https://github.com/dryvist/tofu-proxmox/compare/v3.72.0...v3.73.0) (2026-11-18)


### Features

* **firewall:** allow the pgBackRest exporter scrape on Postgres guests ([#1511](https://github.com/dryvist/tofu-proxmox/issues/1511)) ([8fe37c4](https://github.com/dryvist/tofu-proxmox/commit/8fe37c4ca6afe535a9a0ec464b4400b39e68bd9a))

## [3.72.0](https://github.com/dryvist/tofu-proxmox/compare/v3.71.0...v3.72.0) (2026-11-17)


### Features

* **proxmox-stack:** add the hermes-isolated container tag ([#1507](https://github.com/dryvist/tofu-proxmox/issues/1507)) ([4c6e25c](https://github.com/dryvist/tofu-proxmox/commit/4c6e25cc1f1af645f3305655adafdcf375869ce9))

## [3.71.0](https://github.com/dryvist/tofu-proxmox/compare/v3.70.1...v3.71.0) (2026-11-15)


### Features

* **inventory:** publish llm_gpu_accelerator per GPU container ([#1502](https://github.com/dryvist/tofu-proxmox/issues/1502)) ([e26be3c](https://github.com/dryvist/tofu-proxmox/commit/e26be3cf4c0036aeb4a5de0f7063092f8486016b))


### Bug Fixes

* **firewall:** package-cache egress covers apt and the agent-sandbox VMs ([#1501](https://github.com/dryvist/tofu-proxmox/issues/1501)) ([c5bfacf](https://github.com/dryvist/tofu-proxmox/commit/c5bfacf1cea5b55b3b9f317a3fa828199049b49b))

## [3.70.1](https://github.com/dryvist/tofu-proxmox/compare/v3.70.0...v3.70.1) (2026-11-15)


### Bug Fixes

* **containers:** create NixOS containers after their template downloads ([#1495](https://github.com/dryvist/tofu-proxmox/issues/1495)) ([eb550c5](https://github.com/dryvist/tofu-proxmox/commit/eb550c5f99bda51228ae94a300e42c5bf8cb611b))

## [3.70.0](https://github.com/dryvist/tofu-proxmox/compare/v3.69.0...v3.70.0) (2026-11-13)


### Features

* **firewall:** allow Orca server port on the Herdr guest ([#1492](https://github.com/dryvist/tofu-proxmox/issues/1492)) ([1d504d1](https://github.com/dryvist/tofu-proxmox/commit/1d504d19e13a3f51de3762f8cd5a2b435e7be576))


### Bug Fixes

* **containers:** document the nixos OS type for NixOS templates ([#1494](https://github.com/dryvist/tofu-proxmox/issues/1494)) ([83a4259](https://github.com/dryvist/tofu-proxmox/commit/83a42596ba6033e89913726482618abb31e1782a))
* **firewall:** attach outbound HTTP to the Crawl4AI guest ([#1491](https://github.com/dryvist/tofu-proxmox/issues/1491)) ([7386dbc](https://github.com/dryvist/tofu-proxmox/commit/7386dbc64a9161bf68b32a6b837b393a358c9cd6))
* **firewall:** give the Crawl4AI guest its own API security group ([#1490](https://github.com/dryvist/tofu-proxmox/issues/1490)) ([d6e73a0](https://github.com/dryvist/tofu-proxmox/commit/d6e73a03a9af5abbce23f5759ea11a956d66ae12))

## [3.69.0](https://github.com/dryvist/tofu-proxmox/compare/v3.68.0...v3.69.0) (2026-11-12)


### Features

* **ai:** declare the Crawl4AI guest, firewall rule and ingress route ([#1487](https://github.com/dryvist/tofu-proxmox/issues/1487)) ([801f9b5](https://github.com/dryvist/tofu-proxmox/commit/801f9b574643177845b404103b012fdd7ceaa34e))

## [3.68.0](https://github.com/dryvist/tofu-proxmox/compare/v3.67.0...v3.68.0) (2026-11-11)


### Features

* **agent:** autonomous zcode run j-f51e9711c66375a9 ([#1482](https://github.com/dryvist/tofu-proxmox/issues/1482)) ([d37174e](https://github.com/dryvist/tofu-proxmox/commit/d37174e4adee199728bb6bfaa6f337473f9f3679))
* **agent:** zcode run j-f51e9711c66375a9 ([d37174e](https://github.com/dryvist/tofu-proxmox/commit/d37174e4adee199728bb6bfaa6f337473f9f3679))
* **ingress:** add the vmauth read-only quota route ([#1485](https://github.com/dryvist/tofu-proxmox/issues/1485)) ([0d990e0](https://github.com/dryvist/tofu-proxmox/commit/0d990e05b9fa447b6b37338f4773101578e303ec))


### Bug Fixes

* **constants:** set serving.llm_concurrency to 16 ([#1483](https://github.com/dryvist/tofu-proxmox/issues/1483)) ([fcaec3b](https://github.com/dryvist/tofu-proxmox/commit/fcaec3b836f8e3bd2ed737ebb5a276092bcddae2))

## [3.67.0](https://github.com/dryvist/tofu-proxmox/compare/v3.66.1...v3.67.0) (2026-11-09)


### Features

* **agent:** opencode-local run j-562a866f4c10d3e3 ([6a965d8](https://github.com/dryvist/tofu-proxmox/commit/6a965d853b4a6fefc8d23e6aad23de1f8bb729d0))
* **firewall:** admit the zfs_exporter scrape on the Proxmox hosts ([#1480](https://github.com/dryvist/tofu-proxmox/issues/1480)) ([6a965d8](https://github.com/dryvist/tofu-proxmox/commit/6a965d853b4a6fefc8d23e6aad23de1f8bb729d0))

## [3.66.1](https://github.com/dryvist/tofu-proxmox/compare/v3.66.0...v3.66.1) (2026-11-08)


### Bug Fixes

* **ingress:** serve Dify without the Authelia gate ([c9864c3](https://github.com/dryvist/tofu-proxmox/commit/c9864c398d98d6100ce8fbedfedb06f4f9d77960))
* **ingress:** update the Dify route ([#1476](https://github.com/dryvist/tofu-proxmox/issues/1476)) ([c9864c3](https://github.com/dryvist/tofu-proxmox/commit/c9864c398d98d6100ce8fbedfedb06f4f9d77960))

## [3.66.0](https://github.com/dryvist/tofu-proxmox/compare/v3.65.0...v3.66.0) (2026-11-08)


### Features

* **proxmox-vm:** optional cpu_units weight per VM ([0c01cf5](https://github.com/dryvist/tofu-proxmox/commit/0c01cf5719d15d4d71f0fae6d403f7c126d05273))
* **proxmox-vm:** optional cpu_units weight per VM ([#1473](https://github.com/dryvist/tofu-proxmox/issues/1473)) ([0c01cf5](https://github.com/dryvist/tofu-proxmox/commit/0c01cf5719d15d4d71f0fae6d403f7c126d05273))

## [3.65.0](https://github.com/dryvist/tofu-proxmox/compare/v3.64.0...v3.65.0) (2026-11-08)


### Features

* **ingress:** add OpenHands routes and keep ZCode Web on its own sandbox host ([#1470](https://github.com/dryvist/tofu-proxmox/issues/1470)) ([1e5d888](https://github.com/dryvist/tofu-proxmox/commit/1e5d88820228fedced446f6e445588de603a9177))

## [3.64.0](https://github.com/dryvist/tofu-proxmox/compare/v3.63.0...v3.64.0) (2026-11-07)


### Features

* **constants:** publish the media metrics exporter port ([#1466](https://github.com/dryvist/tofu-proxmox/issues/1466)) ([4043dfa](https://github.com/dryvist/tofu-proxmox/commit/4043dfafdae5f7a6c14c4038ed82055e336640c4))

## [3.63.0](https://github.com/dryvist/tofu-proxmox/compare/v3.62.1...v3.63.0) (2026-11-07)


### Features

* **cache:** publish the package cache endpoints ([#1463](https://github.com/dryvist/tofu-proxmox/issues/1463)) ([db3620a](https://github.com/dryvist/tofu-proxmox/commit/db3620a017f71ae2e193fe0c3a15f1e81f62b00f))

## [3.62.1](https://github.com/dryvist/tofu-proxmox/compare/v3.62.0...v3.62.1) (2026-11-07)


### Bug Fixes

* **proxmox-stack:** exempt the Pepper guest from the Hermes client-tag rule ([#1453](https://github.com/dryvist/tofu-proxmox/issues/1453)) ([d1c870a](https://github.com/dryvist/tofu-proxmox/commit/d1c870af564d3529fde2ae721f803586e0267b20))

## [3.62.0](https://github.com/dryvist/tofu-proxmox/compare/v3.61.0...v3.62.0) (2026-11-07)


### Features

* **firewall:** add the Pepper Hermes guest firewall profile ([#1451](https://github.com/dryvist/tofu-proxmox/issues/1451)) ([78ad33d](https://github.com/dryvist/tofu-proxmox/commit/78ad33d678ae64c5e94612ad25995299f869c896))


### Bug Fixes

* **ingress:** name the routes dropped for a missing backend ([#1449](https://github.com/dryvist/tofu-proxmox/issues/1449)) ([8886f39](https://github.com/dryvist/tofu-proxmox/commit/8886f398d7795ff7add96e1bcc2297fdba874009))
* **ingress:** serve Langfuse OTLP ingest outside the forwardAuth gate ([#1447](https://github.com/dryvist/tofu-proxmox/issues/1447)) ([404e746](https://github.com/dryvist/tofu-proxmox/commit/404e7467693b314a0a4854eddcb0e6dd1033e337))

## [3.61.0](https://github.com/dryvist/tofu-proxmox/compare/v3.60.0...v3.61.0) (2026-11-04)


### Features

* **agent:** zcode run j-c86d5bbdd8c9217c ([8669222](https://github.com/dryvist/tofu-proxmox/commit/8669222e1153036eda53533cfdd760cb80638eea))
* **ingress:** bypass Authelia for the Dify machine API paths ([#1426](https://github.com/dryvist/tofu-proxmox/issues/1426)) ([220454e](https://github.com/dryvist/tofu-proxmox/commit/220454eabfcfb15731e4b9f4e93c7c8a6da731f3))
* **inventory:** publish opt-in VLAN subnets as vlan_cidrs ([#1442](https://github.com/dryvist/tofu-proxmox/issues/1442)) ([51f1a98](https://github.com/dryvist/tofu-proxmox/commit/51f1a98bc1f10a06d37951c3d8a7dfadafb1b27d))

## [3.60.0](https://github.com/dryvist/tofu-proxmox/compare/v3.59.0...v3.60.0) (2026-11-04)


### Features

* **agent:** zcode run j-8986d5c84de425c6 ([2fad171](https://github.com/dryvist/tofu-proxmox/commit/2fad17122001edc9782e740acf423ce32a455e98))

## [3.59.0](https://github.com/dryvist/tofu-proxmox/compare/v3.58.0...v3.59.0) (2026-11-03)


### Features

* allow gated targeted applies ([#1433](https://github.com/dryvist/tofu-proxmox/issues/1433)) ([15de093](https://github.com/dryvist/tofu-proxmox/commit/15de09389454c2fb117a8e209d0790d2531f0bff))


### Bug Fixes

* **firewall:** bind per-service rules to each container's node ([#1431](https://github.com/dryvist/tofu-proxmox/issues/1431)) ([17ca4f3](https://github.com/dryvist/tofu-proxmox/commit/17ca4f3a061023b9b6f831bc7b0861463b071246))
* **proxmox-container:** keep an OCI app container's entrypoint across updates ([#1430](https://github.com/dryvist/tofu-proxmox/issues/1430)) ([d74fbdc](https://github.com/dryvist/tofu-proxmox/commit/d74fbdc7bd9282123185ec1a6a7bf9936d6e6cb6))
* **proxmox-container:** let the host run DHCP for OCI app containers ([#1428](https://github.com/dryvist/tofu-proxmox/issues/1428)) ([a300baf](https://github.com/dryvist/tofu-proxmox/commit/a300baf74216f109eb67363b33f4e670bff0ed65))
* **proxmox-stack:** pull an OCI template only when a container selects it ([#1427](https://github.com/dryvist/tofu-proxmox/issues/1427)) ([e48a4f6](https://github.com/dryvist/tofu-proxmox/commit/e48a4f6f4ca9b79281e29970cb450835f27c0426))

## [3.58.0](https://github.com/dryvist/tofu-proxmox/compare/v3.57.0...v3.58.0) (2026-11-03)


### Features

* add YouTrack (OCI) and Leantime guest support ([#1424](https://github.com/dryvist/tofu-proxmox/issues/1424)) ([5667352](https://github.com/dryvist/tofu-proxmox/commit/56673527ba410d37a4c66816ac0be13ed494f6a1))
* **firewall:** admit each specialist-eval guest's platform port ([#1421](https://github.com/dryvist/tofu-proxmox/issues/1421)) ([f8052f2](https://github.com/dryvist/tofu-proxmox/commit/f8052f2274655534c90dd20416152bd7f8397d7c))
* **proxmox-stack:** add youtrack (OCI image) and leantime guests ([5667352](https://github.com/dryvist/tofu-proxmox/commit/56673527ba410d37a4c66816ac0be13ed494f6a1))

## [3.57.0](https://github.com/dryvist/tofu-proxmox/compare/v3.56.1...v3.57.0) (2026-11-02)


### Features

* accept the public router_key_class ([#1419](https://github.com/dryvist/tofu-proxmox/issues/1419)) ([78548b4](https://github.com/dryvist/tofu-proxmox/commit/78548b485baabef0265043872de57d3e02d7fb57))
* accept the public router_key_class and read the class list from the schema ([78548b4](https://github.com/dryvist/tofu-proxmox/commit/78548b485baabef0265043872de57d3e02d7fb57))
* **agents:** accept per-profile Slack report channels on an agent ([#1417](https://github.com/dryvist/tofu-proxmox/issues/1417)) ([17b6d46](https://github.com/dryvist/tofu-proxmox/commit/17b6d46299744708fd11213d3ecbdaf992e2b681))

## [3.56.1](https://github.com/dryvist/tofu-proxmox/compare/v3.56.0...v3.56.1) (2026-11-02)


### Bug Fixes

* **schema:** accept the local router key class for agents ([#1415](https://github.com/dryvist/tofu-proxmox/issues/1415)) ([aead700](https://github.com/dryvist/tofu-proxmox/commit/aead700c50a72032d174dd2823c72b9dfb8cf5c1))

## [3.56.0](https://github.com/dryvist/tofu-proxmox/compare/v3.55.0...v3.56.0) (2026-11-02)


### Features

* **agents:** allow the local router key class ([#1412](https://github.com/dryvist/tofu-proxmox/issues/1412)) ([f7c3e01](https://github.com/dryvist/tofu-proxmox/commit/f7c3e0145796510e0b37157a41b19b9438e133a5))
* **ingress:** pool hatchet routes over docker-ai guests with an h2c engine route ([#1409](https://github.com/dryvist/tofu-proxmox/issues/1409)) ([e2810cc](https://github.com/dryvist/tofu-proxmox/commit/e2810cc8438c2b2dffca3817336d97921ce8310c))


### Bug Fixes

* **firewall:** limit the Hatchet engine health port to the ingress hosts ([#1410](https://github.com/dryvist/tofu-proxmox/issues/1410)) ([125bcbd](https://github.com/dryvist/tofu-proxmox/commit/125bcbd55984e2ecb377f20b0c8111b0bde8a3d9))

## [3.55.0](https://github.com/dryvist/tofu-proxmox/compare/v3.54.0...v3.55.0) (2026-11-01)


### Features

* **ingress:** pool hatchet routes over docker-ai guests with an h2c engine route ([#1407](https://github.com/dryvist/tofu-proxmox/issues/1407)) ([4d6e778](https://github.com/dryvist/tofu-proxmox/commit/4d6e7784d6830e0f78a1d2ea9ebea5e1f822d0c0))

## [3.54.0](https://github.com/dryvist/tofu-proxmox/compare/v3.53.0...v3.54.0) (2026-11-01)


### Features

* add logical owners to the agent inventory ([#1401](https://github.com/dryvist/tofu-proxmox/issues/1401)) ([e955942](https://github.com/dryvist/tofu-proxmox/commit/e955942fe9411d1daffd05c1de41dbeb9dabce4a))


### Bug Fixes

* **ingress:** select named gateway failover members ([#1404](https://github.com/dryvist/tofu-proxmox/issues/1404)) ([d6e3a9c](https://github.com/dryvist/tofu-proxmox/commit/d6e3a9c7784f34112b9a9003cd7f25c804fe1746))

## [3.53.0](https://github.com/dryvist/tofu-proxmox/compare/v3.52.1...v3.53.0) (2026-11-01)


### Features

* **placement:** refuse a guest on a node of a different CPU vendor ([#1398](https://github.com/dryvist/tofu-proxmox/issues/1398)) ([a98f2aa](https://github.com/dryvist/tofu-proxmox/commit/a98f2aa3581bfb2b59ad1355a0cdeeb356332b02))

## [3.52.1](https://github.com/dryvist/tofu-proxmox/compare/v3.52.0...v3.52.1) (2026-10-31)


### Bug Fixes

* **inventory:** publish Hindsight as enabled ([#1395](https://github.com/dryvist/tofu-proxmox/issues/1395)) ([2868e43](https://github.com/dryvist/tofu-proxmox/commit/2868e430bf63127383ec2e611f30a94c2d949a0c))

## [3.52.0](https://github.com/dryvist/tofu-proxmox/compare/v3.51.1...v3.52.0) (2026-10-30)


### Features

* **ingress:** support authenticated external backends ([#1391](https://github.com/dryvist/tofu-proxmox/issues/1391)) ([d1119d1](https://github.com/dryvist/tofu-proxmox/commit/d1119d1f8ff66dadeac4cd5c84fa1f03f6d9e29d))

## [3.51.1](https://github.com/dryvist/tofu-proxmox/compare/v3.51.0...v3.51.1) (2026-10-30)


### Bug Fixes

* **inventory:** publish shared Hindsight desired state ([4259a8e](https://github.com/dryvist/tofu-proxmox/commit/4259a8e34b0bf7a8dd92fced29ce028880315435))

## [3.51.0](https://github.com/dryvist/tofu-proxmox/compare/v3.50.0...v3.51.0) (2026-10-29)


### Features

* **firecrawl:** declare the page-extraction server container in the example deployment ([#1385](https://github.com/dryvist/tofu-proxmox/issues/1385)) ([104c216](https://github.com/dryvist/tofu-proxmox/commit/104c2165e637ef22baf7cc13090d8ff3b8441286))
* **ingress:** route pbs to its container when one is declared ([#1378](https://github.com/dryvist/tofu-proxmox/issues/1378)) ([6be3294](https://github.com/dryvist/tofu-proxmox/commit/6be3294857c3b96d6f12de9afeb18f69b213c450))
* **llm-fabric:** add the GPU serving port and llm-gpu-small-router tag ([#1380](https://github.com/dryvist/tofu-proxmox/issues/1380)) ([ab6e93a](https://github.com/dryvist/tofu-proxmox/commit/ab6e93ad156a1d4e59cdbbe1fbc1d70256333477))


### Bug Fixes

* **storage:** count dataset storage IDs as usable datastores ([#1382](https://github.com/dryvist/tofu-proxmox/issues/1382)) ([51266db](https://github.com/dryvist/tofu-proxmox/commit/51266db74e7d46e98123354ae83e3bdddac8031f))

## [3.50.0](https://github.com/dryvist/tofu-proxmox/compare/v3.49.0...v3.50.0) (2026-10-25)


### Features

* **firewall:** admit the Hermes A2A listener port from internal networks ([#1376](https://github.com/dryvist/tofu-proxmox/issues/1376)) ([6e96db8](https://github.com/dryvist/tofu-proxmox/commit/6e96db883fbd07a66795492d36686c1f86bd77fe))

## [3.49.0](https://github.com/dryvist/tofu-proxmox/compare/v3.48.0...v3.49.0) (2026-10-25)


### Features

* **inventory:** publish workstation identities from the deployment ([#1373](https://github.com/dryvist/tofu-proxmox/issues/1373)) ([95fa2f6](https://github.com/dryvist/tofu-proxmox/commit/95fa2f611162c743e644bc9e883fd9d062340c22))

## [3.48.0](https://github.com/dryvist/tofu-proxmox/compare/v3.47.0...v3.48.0) (2026-10-24)


### Features

* **firewall:** allow Hatchet web and engine ports ([#1370](https://github.com/dryvist/tofu-proxmox/issues/1370)) ([0c20056](https://github.com/dryvist/tofu-proxmox/commit/0c20056e395ed595641708ad148599cddda043bf))
* **ingress:** add homebox web route and firewall rules ([#1357](https://github.com/dryvist/tofu-proxmox/issues/1357)) ([d8dc4ac](https://github.com/dryvist/tofu-proxmox/commit/d8dc4ac8df450992f2e1a6be076244e8ff84a8e3))
* **ingress:** add remote-write route and otel route health probe ([#1366](https://github.com/dryvist/tofu-proxmox/issues/1366)) ([f70364f](https://github.com/dryvist/tofu-proxmox/commit/f70364f64beb7f363192ddde1253dfcf854dc817))
* **proxmox-stack:** add a per-agent trust_tier to the agent roster ([#1368](https://github.com/dryvist/tofu-proxmox/issues/1368)) ([94e6985](https://github.com/dryvist/tofu-proxmox/commit/94e6985027bcce7af72db0b55f37e50710418883))
* **proxmox-stack:** add Hatchet service ports and web route ([#1363](https://github.com/dryvist/tofu-proxmox/issues/1363)) ([04294fd](https://github.com/dryvist/tofu-proxmox/commit/04294fd7d683de80ef797a9ce4568079b214c60a))


### Bug Fixes

* **firewall:** allow DCGM exporter scrape on GPU guests ([#1365](https://github.com/dryvist/tofu-proxmox/issues/1365)) ([2545a2b](https://github.com/dryvist/tofu-proxmox/commit/2545a2b10262b0691c401653ed9c426aeacf3c79))
* **firewall:** allow outbound HTTPS from Homebox ([#1364](https://github.com/dryvist/tofu-proxmox/issues/1364)) ([3f0dd25](https://github.com/dryvist/tofu-proxmox/commit/3f0dd252362692cb16dad591f8f302810d9c2c8f))
* **renovate:** pin Terraform providers to locked versions ([#1359](https://github.com/dryvist/tofu-proxmox/issues/1359)) ([43ba4a4](https://github.com/dryvist/tofu-proxmox/commit/43ba4a4fa6ba3c9fcd382c5add6aa7c7abfdf54e))
* update default Proxmox Debian CT template ([#1360](https://github.com/dryvist/tofu-proxmox/issues/1360)) ([f8f9558](https://github.com/dryvist/tofu-proxmox/commit/f8f95585ffd7a5820e34a06e67db19f20d854877))

## [3.47.0](https://github.com/dryvist/tofu-proxmox/compare/v3.46.1...v3.47.0) (2026-10-23)


### Features

* expose small-model trial service port ([#1356](https://github.com/dryvist/tofu-proxmox/issues/1356)) ([b51e9d8](https://github.com/dryvist/tofu-proxmox/commit/b51e9d89b53b44897ab09538a7a763cddd7d586a))

## [3.46.1](https://github.com/dryvist/tofu-proxmox/compare/v3.46.0...v3.46.1) (2026-10-20)


### Bug Fixes

* **outputs:** remove the vm_network_info output ([#1353](https://github.com/dryvist/tofu-proxmox/issues/1353)) ([59376d2](https://github.com/dryvist/tofu-proxmox/commit/59376d2de41e1177d80cabfb37018096cc737243))

## [3.46.0](https://github.com/dryvist/tofu-proxmox/compare/v3.45.1...v3.46.0) (2026-10-20)


### Features

* **inventory:** publish storage-backed LXC mount sizes ([#1350](https://github.com/dryvist/tofu-proxmox/issues/1350)) ([25cbc7c](https://github.com/dryvist/tofu-proxmox/commit/25cbc7c7b15d988f87321f5deab180ad898dd1d7))

## [3.45.1](https://github.com/dryvist/tofu-proxmox/compare/v3.45.0...v3.45.1) (2026-10-20)


### Bug Fixes

* **proxmox-stack:** default migration for HA-replicated guests ([#1347](https://github.com/dryvist/tofu-proxmox/issues/1347)) ([bbc6c6b](https://github.com/dryvist/tofu-proxmox/commit/bbc6c6bad83b3419bdcbce237c711ccbf3a9fbb4))

## [3.45.0](https://github.com/dryvist/tofu-proxmox/compare/v3.44.0...v3.45.0) (2026-10-20)


### Features

* **firewall:** add an inbound rule for the next API port ([#1342](https://github.com/dryvist/tofu-proxmox/issues/1342)) ([9f7fe79](https://github.com/dryvist/tofu-proxmox/commit/9f7fe79cad71a33242954496872a755a2f906d53))


### Bug Fixes

* **aws-infra:** give the ACME provider credentials while the flag is off ([#1344](https://github.com/dryvist/tofu-proxmox/issues/1344)) ([31d8165](https://github.com/dryvist/tofu-proxmox/commit/31d8165643bad513f13c282b2fa14436b1e2f240))

## [3.44.0](https://github.com/dryvist/tofu-proxmox/compare/v3.43.0...v3.44.0) (2026-10-19)


### Features

* add Strata to GPU engine selector ([#1332](https://github.com/dryvist/tofu-proxmox/issues/1332)) ([97d4471](https://github.com/dryvist/tofu-proxmox/commit/97d4471bfc8e636c5fda1fb0224c17e6b93df021))


### Bug Fixes

* allow mocked CIDR test fixture in gitleaks ([#1338](https://github.com/dryvist/tofu-proxmox/issues/1338)) ([94ce02e](https://github.com/dryvist/tofu-proxmox/commit/94ce02ea3b06a13a76e2914d6528f44e46c957df))
* allow synthetic CIDR fixture in gitleaks ([94ce02e](https://github.com/dryvist/tofu-proxmox/commit/94ce02ea3b06a13a76e2914d6528f44e46c957df))
* use documentation CIDRs in placement migration test ([#1339](https://github.com/dryvist/tofu-proxmox/issues/1339)) ([024fbfd](https://github.com/dryvist/tofu-proxmox/commit/024fbfdc6f4193a69a4255963332cde2472c842f))

## [3.43.0](https://github.com/dryvist/tofu-proxmox/compare/v3.42.0...v3.43.0) (2026-10-16)


### Features

* add opt-in container migration ([#1330](https://github.com/dryvist/tofu-proxmox/issues/1330)) ([b0bb9f0](https://github.com/dryvist/tofu-proxmox/commit/b0bb9f0debaf6a8de00ffb05b562dcd3e6ff5fbb))

## [3.42.0](https://github.com/dryvist/tofu-proxmox/compare/v3.41.0...v3.42.0) (2026-10-14)


### Features

* **proxmox-stack:** declare the Phoenix database exporter service port ([#1321](https://github.com/dryvist/tofu-proxmox/issues/1321)) ([6bd8999](https://github.com/dryvist/tofu-proxmox/commit/6bd89998337a933e154a901764243aca0d817dd8))

## [3.41.0](https://github.com/dryvist/tofu-proxmox/compare/v3.40.0...v3.41.0) (2026-10-14)


### Features

* **proxmox-stack:** publish the LLM router probe paths as pipeline constants ([#1318](https://github.com/dryvist/tofu-proxmox/issues/1318)) ([3450ff5](https://github.com/dryvist/tofu-proxmox/commit/3450ff55a36376b8b503d21879fb300597f522fd))

## [3.40.0](https://github.com/dryvist/tofu-proxmox/compare/v3.39.0...v3.40.0) (2026-10-14)


### Features

* **firewall:** allow router to classifier service port ([#1313](https://github.com/dryvist/tofu-proxmox/issues/1313)) ([bcd29e6](https://github.com/dryvist/tofu-proxmox/commit/bcd29e6b42d84b434fe3d0addb770e33e5e7341f))

## [3.39.0](https://github.com/dryvist/tofu-proxmox/compare/v3.38.0...v3.39.0) (2026-10-14)


### Features

* **proxmox-stack:** allow one llm-gpu-classify guest per GPU node ([#1309](https://github.com/dryvist/tofu-proxmox/issues/1309)) ([1999976](https://github.com/dryvist/tofu-proxmox/commit/19999765ae73c6aaf69219fd23a172f4089bb87e))

## [3.38.0](https://github.com/dryvist/tofu-proxmox/compare/v3.37.0...v3.38.0) (2026-10-13)


### Features

* **git-mirror:** route mirror listeners and add guest example ([#1299](https://github.com/dryvist/tofu-proxmox/issues/1299)) ([9280741](https://github.com/dryvist/tofu-proxmox/commit/9280741d5a3769dad961a689411c4e7d941b1699))
* **proxmox:** add source class attribute to owned Splunk ingress routes ([#1303](https://github.com/dryvist/tofu-proxmox/issues/1303)) ([0f04223](https://github.com/dryvist/tofu-proxmox/commit/0f042237f24c82517d486b3a8300be30eebfb6cb))


### Bug Fixes

* **git-mirror:** tag the example guest managed-secrets ([#1304](https://github.com/dryvist/tofu-proxmox/issues/1304)) ([4ccdff1](https://github.com/dryvist/tofu-proxmox/commit/4ccdff1135993d9335e460d8fffb81f74ee8ab72))

## [3.37.0](https://github.com/dryvist/tofu-proxmox/compare/v3.36.0...v3.37.0) (2026-10-13)


### Features

* **firewall:** scope roster agent access to owned system hosts ([#1290](https://github.com/dryvist/tofu-proxmox/issues/1290)) ([f3bbf11](https://github.com/dryvist/tofu-proxmox/commit/f3bbf114f4ef376ac684c410f8d2bc08cb9a58b1))
* **guests:** declare expected average and peak resources per guest ([#1280](https://github.com/dryvist/tofu-proxmox/issues/1280)) ([f163ba0](https://github.com/dryvist/tofu-proxmox/commit/f163ba0ce14b645237af66d54e606313ed0f9601))
* **imports:** adopt the Splunk VM from a desired-state flag ([#1294](https://github.com/dryvist/tofu-proxmox/issues/1294)) ([d6260f5](https://github.com/dryvist/tofu-proxmox/commit/d6260f581bff3d68d14352baff17c35d04c88f7c))
* **proxmox-stack:** add a source class to owned Splunk ingress routes ([#1291](https://github.com/dryvist/tofu-proxmox/issues/1291)) ([4d3edda](https://github.com/dryvist/tofu-proxmox/commit/4d3edda11ecc1f0b72f9a341b07e4c9184c1549e))
* **proxmox-stack:** add the optional container agent roster and publish agents ([#1288](https://github.com/dryvist/tofu-proxmox/issues/1288)) ([1209dbd](https://github.com/dryvist/tofu-proxmox/commit/1209dbd934fa56cda207278c20e76be76714a4a7))
* **proxmox-stack:** enforce one GPU passthrough container per node ([#1292](https://github.com/dryvist/tofu-proxmox/issues/1292)) ([6c5bb5a](https://github.com/dryvist/tofu-proxmox/commit/6c5bb5ade71a9943c8665bfb3d1ae6f821319b32))
* **proxmox-stack:** name GPU guests by role and add a pinned small GPU guest ([#1296](https://github.com/dryvist/tofu-proxmox/issues/1296)) ([e9d381c](https://github.com/dryvist/tofu-proxmox/commit/e9d381ce64ee8495e4262a35fcfbd706ce712e73))
* **proxmox-stack:** require langfuse and clickhouse on one node ([#1293](https://github.com/dryvist/tofu-proxmox/issues/1293)) ([fcd9eb0](https://github.com/dryvist/tofu-proxmox/commit/fcd9eb054f8c7cf6a4510e1eeaf3a801c1cfbeda))
* **proxmox-stack:** validate agent owned systems and roster container tags ([#1289](https://github.com/dryvist/tofu-proxmox/issues/1289)) ([38667bf](https://github.com/dryvist/tofu-proxmox/commit/38667bfbc857cf2f8179a437a8909f725dc49b13))


### Bug Fixes

* **inventory:** publish the Splunk node from splunk_node_name ([c928071](https://github.com/dryvist/tofu-proxmox/commit/c9280711e5f36a91dcfa6a7828fa2d58121f60f2))
* **inventory:** publish the Splunk node from splunk_node_name ([#1295](https://github.com/dryvist/tofu-proxmox/issues/1295)) ([3b74a45](https://github.com/dryvist/tofu-proxmox/commit/3b74a45e6710a5c5ae85412349e12e328b09df02))

## [3.36.0](https://github.com/dryvist/tofu-proxmox/compare/v3.35.0...v3.36.0) (2026-10-11)


### Features

* **openbao:** accept object-form placement peers with an explicit vm_id ([#1267](https://github.com/dryvist/tofu-proxmox/issues/1267)) ([6b57c05](https://github.com/dryvist/tofu-proxmox/commit/6b57c053ae64852c292ab86a74930c29f76fa011))
* rename the Ada Lovelace GPU guest to llm-ada-lovelace-6X-16G ([280153f](https://github.com/dryvist/tofu-proxmox/commit/280153f0b4d939b4d2a56a40526e7e4a8561f39d))
* rename the Ada Lovelace GPU guest to llm-ada-lovelace-6X-16G ([72029fa](https://github.com/dryvist/tofu-proxmox/commit/72029fa5fe289ece88151f9fd6d6b4e4c88962b8))


### Bug Fixes

* **aws-infra:** add the ACME user to its group with aws_iam_user_group_membership ([#1266](https://github.com/dryvist/tofu-proxmox/issues/1266)) ([3779242](https://github.com/dryvist/tofu-proxmox/commit/3779242136d56b6cd2ab3df6c6a92576478970e0))

## [3.35.0](https://github.com/dryvist/tofu-proxmox/compare/v3.34.0...v3.35.0) (2026-10-09)


### Features

* **imports:** drive container adoption from a per-container flag ([#1257](https://github.com/dryvist/tofu-proxmox/issues/1257)) ([65e2fd4](https://github.com/dryvist/tofu-proxmox/commit/65e2fd4f541e32e62dc9f5251ec936ab4c06d765))


### Bug Fixes

* **ci:** grant actions: read to daily run limit callers ([d7d6c8a](https://github.com/dryvist/tofu-proxmox/commit/d7d6c8a4afe1fc1285514cd9540bc7d841b82465))
* **ci:** grant actions: read to daily run limit reusables ([a7adb21](https://github.com/dryvist/tofu-proxmox/commit/a7adb21846c1a16a8eec77898b38fe6e80c686ae))

## [3.34.0](https://github.com/dryvist/tofu-proxmox/compare/v3.33.0...v3.34.0) (2026-10-07)


### Features

* **inventory:** publish node capability tags ([3d9f953](https://github.com/dryvist/tofu-proxmox/commit/3d9f953a776ba22fd7a975afa725a64c3f018d9e))
* **inventory:** publish shared cache endpoint URLs ([9eab0d2](https://github.com/dryvist/tofu-proxmox/commit/9eab0d2af40d8721e80f9f5484a4e25916d0d579))
* **inventory:** publish shared cache endpoint URLs ([c1cd553](https://github.com/dryvist/tofu-proxmox/commit/c1cd553a52abb72888f1cb0d3401245feded1b54))
* **placement:** enforce guest memory budgets ([#1251](https://github.com/dryvist/tofu-proxmox/issues/1251)) ([c1bd6e0](https://github.com/dryvist/tofu-proxmox/commit/c1bd6e08e6f71f014f769cb724d5a60cb61e6c13))
* **serving:** publish active profile and MLX concurrency ([32bc75c](https://github.com/dryvist/tofu-proxmox/commit/32bc75c519be90efb0cc73c8636c54ec3a0112e0))
* **serving:** publish active profile and MLX concurrency ([1ca5a60](https://github.com/dryvist/tofu-proxmox/commit/1ca5a60d795fd394e148c9d350505160bb83701a))
* **tofu:** add selector-driven GPU engine guests ([eeda2e6](https://github.com/dryvist/tofu-proxmox/commit/eeda2e6207d315f4b9fe7072b8e4fad4cb45ea3c))
* **tofu:** rename Ada Lovelace GPU guest references ([0ad6ceb](https://github.com/dryvist/tofu-proxmox/commit/0ad6cebc530c5137bd5f86cef3ac70bf9036895e))
* **tofu:** rename Ada Lovelace GPU guest references ([d175962](https://github.com/dryvist/tofu-proxmox/commit/d1759623165ff20dde37a4a6e67a96a1d100f754))
* **tofu:** rename Blackwell GPU guest references ([8dbef24](https://github.com/dryvist/tofu-proxmox/commit/8dbef2466ec8f7a8a9605a6a0e5c9394476648e0))
* **tofu:** rename Blackwell GPU guest references ([3e7c687](https://github.com/dryvist/tofu-proxmox/commit/3e7c687cd6d05f86431d8f79c12f89428fa96df9))

## [3.33.0](https://github.com/dryvist/tofu-proxmox/compare/v3.32.0...v3.33.0) (2026-10-07)


### Features

* **proxmox-stack:** publish a reviewed SSH host key per node ([#1240](https://github.com/dryvist/tofu-proxmox/issues/1240)) ([575b411](https://github.com/dryvist/tofu-proxmox/commit/575b411307c8157a60b4bbe31c80b9008444b2b2))
* **tofu-proxmox:** declare the single-GPU serving guest and its HTTPS name ([#1239](https://github.com/dryvist/tofu-proxmox/issues/1239)) ([2437f6e](https://github.com/dryvist/tofu-proxmox/commit/2437f6eb5251b77139710f2d81a3fa044b0ed9d4))
* **tofu-proxmox:** publish model origin mount contract ([#1238](https://github.com/dryvist/tofu-proxmox/issues/1238)) ([7e6a940](https://github.com/dryvist/tofu-proxmox/commit/7e6a9408fadb95e04dd9dcc982816718d937718c))


### Bug Fixes

* **containers:** enforce LiteLLM memory floor ([#1234](https://github.com/dryvist/tofu-proxmox/issues/1234)) ([d97abcd](https://github.com/dryvist/tofu-proxmox/commit/d97abcd3a9d2e94962c75b3e829a50c27c3521ad))

## [3.32.0](https://github.com/dryvist/tofu-proxmox/compare/v3.31.0...v3.32.0) (2026-10-06)


### Features

* **tofu:** publish model cache and NFS mounts ([#1231](https://github.com/dryvist/tofu-proxmox/issues/1231)) ([16890e1](https://github.com/dryvist/tofu-proxmox/commit/16890e14fcf60dcbc5ce1a029db99564c59af04f))

## [3.31.0](https://github.com/dryvist/tofu-proxmox/compare/v3.30.0...v3.31.0) (2026-10-04)


### Features

* **firewall:** allow Cribl Stream HEC input ([#1227](https://github.com/dryvist/tofu-proxmox/issues/1227)) ([c490088](https://github.com/dryvist/tofu-proxmox/commit/c490088fa1e54c5da696060d772495f8ca7582fe))


### Bug Fixes

* **observability:** map LlamaIndex logs to Cribl ([#1226](https://github.com/dryvist/tofu-proxmox/issues/1226)) ([9748cc7](https://github.com/dryvist/tofu-proxmox/commit/9748cc7d9746059720fe653bae76874207d6c292))

## [3.30.0](https://github.com/dryvist/tofu-proxmox/compare/v3.29.0...v3.30.0) (2026-10-04)


### Features

* **firewall:** add agent-sandbox VM profile ([bf1568c](https://github.com/dryvist/tofu-proxmox/commit/bf1568c1e557c6a11fb4a5ce4d24eb9dc19133ba))
* **firewall:** add agent-sandbox VM profile ([7d3d576](https://github.com/dryvist/tofu-proxmox/commit/7d3d5763a5cc32a499868fbbcdb5f88deab0c79a))
* **ingress:** add SSO-gated ZCode Web route ([#1222](https://github.com/dryvist/tofu-proxmox/issues/1222)) ([45ea89d](https://github.com/dryvist/tofu-proxmox/commit/45ea89de88d3af6565aecc60ffa673c6a2bcda20))


### Bug Fixes

* **proxmox-container:** publish container_mount_points with one entry per path ([#1220](https://github.com/dryvist/tofu-proxmox/issues/1220)) ([4b8c706](https://github.com/dryvist/tofu-proxmox/commit/4b8c706f49f625dc7d6f08e2eb3452d75031e875))

## [3.29.0](https://github.com/dryvist/tofu-proxmox/compare/v3.28.0...v3.29.0) (2026-10-03)


### Features

* **homarr:** generate one ingress route per homarr guest ([#1215](https://github.com/dryvist/tofu-proxmox/issues/1215)) ([561fcaf](https://github.com/dryvist/tofu-proxmox/commit/561fcaffa22b1e47cd2d4152ae743b0781aac371))
* publish cluster ingress identities and workstation profile ([#1213](https://github.com/dryvist/tofu-proxmox/issues/1213)) ([e211606](https://github.com/dryvist/tofu-proxmox/commit/e211606995b819d24f06af3b9a9aa9e2d954059e))
* scoped ACME DNS-01 IAM group/policy (flagged off) ([#1214](https://github.com/dryvist/tofu-proxmox/issues/1214)) ([ac1f6db](https://github.com/dryvist/tofu-proxmox/commit/ac1f6dbfeb1639da5bd28820571333e0cf71c1b1))

## [3.28.0](https://github.com/dryvist/tofu-proxmox/compare/v3.27.0...v3.28.0) (2026-10-02)


### Features

* **naming:** generated hostnames for new containers/VMs ([7e51317](https://github.com/dryvist/tofu-proxmox/commit/7e51317a6b5a5c569cccfe7deb0a50a12901b97f))
* **proxmox-vm:** boot a VM from an imported vendor disk image ([85e5fde](https://github.com/dryvist/tofu-proxmox/commit/85e5fdefb6d04628948f5f0ef66feb987a82a1b1))


### Bug Fixes

* **ingress:** lift first-header limit on the memory API route ([#1204](https://github.com/dryvist/tofu-proxmox/issues/1204)) ([a54a68a](https://github.com/dryvist/tofu-proxmox/commit/a54a68ae6df985f0407836fca63b956b12fde9e7))

## [3.27.0](https://github.com/dryvist/tofu-proxmox/compare/v3.26.0...v3.27.0) (2026-09-26)


### Features

* **proxmox-stack:** register PVE's native metric server into Cribl ([#1184](https://github.com/dryvist/tofu-proxmox/issues/1184)) ([517d8c6](https://github.com/dryvist/tofu-proxmox/commit/517d8c6e960a058cfb98bc86d9305308a9dc4349))

## [3.26.0](https://github.com/dryvist/tofu-proxmox/compare/v3.25.1...v3.26.0) (2026-09-26)


### Features

* **firewall:** add a dedicated Cribl S2S port for Edge metric events ([#1183](https://github.com/dryvist/tofu-proxmox/issues/1183)) ([80ef478](https://github.com/dryvist/tofu-proxmox/commit/80ef4784df38d6bd1a04a42fdb3eaa2b7ae65458))
* **firewall:** allow the Prometheus scraper to reach Hindsight and agentgateway metrics ([#1189](https://github.com/dryvist/tofu-proxmox/issues/1189)) ([8adfb9a](https://github.com/dryvist/tofu-proxmox/commit/8adfb9a65ceda621f7960b893e426b0c7f0547fb))
* **inventory:** add per-container ansible_connection and fqdn fields ([#1188](https://github.com/dryvist/tofu-proxmox/issues/1188)) ([7c77b25](https://github.com/dryvist/tofu-proxmox/commit/7c77b25f4e00500b5a819a613397f63c913ae5ed))
* **proxmox-stack:** publish the models mount's allocation spec ([#1191](https://github.com/dryvist/tofu-proxmox/issues/1191)) ([ac30ffa](https://github.com/dryvist/tofu-proxmox/commit/ac30ffa0c0d04e1448427b01c2c98aecd0e0dd4c))


### Bug Fixes

* **firewall:** allow the Prometheus scraper to reach guest node_exporter ([#1190](https://github.com/dryvist/tofu-proxmox/issues/1190)) ([48fb303](https://github.com/dryvist/tofu-proxmox/commit/48fb303ed9f84d4ae4a050dfe318d44007fb96cc))

## [3.25.1](https://github.com/dryvist/tofu-proxmox/compare/v3.25.0...v3.25.1) (2026-09-26)


### Bug Fixes

* **ci:** pass upstream-released event_type to dispatch-consumers ([#1182](https://github.com/dryvist/tofu-proxmox/issues/1182)) ([8a78f38](https://github.com/dryvist/tofu-proxmox/commit/8a78f38a0806812ad2ed40e00205d22c8d43bf43))

## [3.25.0](https://github.com/dryvist/tofu-proxmox/compare/v3.24.0...v3.25.0) (2026-09-25)


### Features

* **wall:** route, port and firewall for the server-room wall guest ([#1178](https://github.com/dryvist/tofu-proxmox/issues/1178)) ([0f63a0c](https://github.com/dryvist/tofu-proxmox/commit/0f63a0cad225b93de0a00707e5771af32ec43285))

## [3.24.0](https://github.com/dryvist/tofu-proxmox/compare/v3.23.0...v3.24.0) (2026-09-24)


### Features

* **deployment-source:** read deployment.json from a local file, else RustFS ([#1174](https://github.com/dryvist/tofu-proxmox/issues/1174)) ([70ef620](https://github.com/dryvist/tofu-proxmox/commit/70ef620ae6599a1b5212dff86094b59334b2abbb))

## [3.23.0](https://github.com/dryvist/tofu-proxmox/compare/v3.22.0...v3.23.0) (2026-09-23)


### Features

* **cloud-init:** bake OpenBao SSH-CA trust into new guests at birth ([#1158](https://github.com/dryvist/tofu-proxmox/issues/1158)) ([f78a17e](https://github.com/dryvist/tofu-proxmox/commit/f78a17e06211f285aa543a2079e506e29fe89c0c))
* **dashboards:** distinguishable Hermes route titles, friendly section names ([#1166](https://github.com/dryvist/tofu-proxmox/issues/1166)) ([868c150](https://github.com/dryvist/tofu-proxmox/commit/868c15089cda5195ae5f704e4e4bda3b705afb21))
* **ingress:** add hrw loadBalancer strategy to the llm pools ([#1160](https://github.com/dryvist/tofu-proxmox/issues/1160)) ([b3ba764](https://github.com/dryvist/tofu-proxmox/commit/b3ba764392c3ec409bd3968f366cd3fcf6e4cd4b))
* **ingress:** add openbao failover fallback pool ([#1157](https://github.com/dryvist/tofu-proxmox/issues/1157)) ([1e4f0c0](https://github.com/dryvist/tofu-proxmox/commit/1e4f0c06f87358f0e9f3fddfd25fe0339752c8d4))
* **ingress:** split llm-ui onto its own hostname, gate the legacy path ([#1159](https://github.com/dryvist/tofu-proxmox/issues/1159)) ([9b476a7](https://github.com/dryvist/tofu-proxmox/commit/9b476a774cc1d431d2c770e04e336996ae1e738b))
* **proxmox-vm:** declare the VM machine type ([#1167](https://github.com/dryvist/tofu-proxmox/issues/1167)) ([1ef52ec](https://github.com/dryvist/tofu-proxmox/commit/1ef52ecad90369383993718734e028fa7c734713))


### Bug Fixes

* **firewall:** scope the LLM router port to ingress and Prometheus ([#1161](https://github.com/dryvist/tofu-proxmox/issues/1161)) ([db1ef37](https://github.com/dryvist/tofu-proxmox/commit/db1ef379045e8d15d936a8abe8656c33e022c781))
* **proxmox-stack:** derive the LLM router ingress pool by tag, not name ([#1162](https://github.com/dryvist/tofu-proxmox/issues/1162)) ([91294d1](https://github.com/dryvist/tofu-proxmox/commit/91294d17f86b677b4d34d7163a9430908d1b23fe))
* **ssh-ca:** start the trust vendor-data at #cloud-config ([#1165](https://github.com/dryvist/tofu-proxmox/issues/1165)) ([17ba824](https://github.com/dryvist/tofu-proxmox/commit/17ba82447ce2f0c9b936835fdf9e57868f581e98))

## [3.22.0](https://github.com/dryvist/tofu-proxmox/compare/v3.21.1...v3.22.0) (2026-09-21)


### Features

* **proxmox-container:** add read_only mount_point option ([#1144](https://github.com/dryvist/tofu-proxmox/issues/1144)) ([817b9b4](https://github.com/dryvist/tofu-proxmox/commit/817b9b4020ca3ca0efb2d8864b4cfa6a8bce50af))

## [3.21.1](https://github.com/dryvist/tofu-proxmox/compare/v3.21.0...v3.21.1) (2026-09-21)


### Bug Fixes

* **ingress:** the openbao route sets its own health-check interval and timeout ([#1147](https://github.com/dryvist/tofu-proxmox/issues/1147)) ([41fb7f0](https://github.com/dryvist/tofu-proxmox/commit/41fb7f06ada40ce77a8f317beb94e491c188c0e9))

## [3.21.0](https://github.com/dryvist/tofu-proxmox/compare/v3.20.0...v3.21.0) (2026-09-20)


### Features

* **ingress:** front the 4080 guest's llama-server UI behind Authelia ([38ab155](https://github.com/dryvist/tofu-proxmox/commit/38ab15561399853c0582a02bda4b1c9920a6047f))
* **ingress:** front the 4080 guest's llama-server UI behind Authelia ([8685191](https://github.com/dryvist/tofu-proxmox/commit/868519177e4440715d61783e8019bf430fdca772))
* **naming:** generate every guest name as &lt;app&gt;-&lt;vmid&gt; ([c10dda6](https://github.com/dryvist/tofu-proxmox/commit/c10dda6a8913ae6ce9dd75f8644ac17821c05a62))
* **naming:** generate every guest name as &lt;app&gt;-&lt;vmid&gt; ([44b1693](https://github.com/dryvist/tofu-proxmox/commit/44b16934bd2f3d775692a84cad4e696940bc243a))


### Bug Fixes

* **ingress:** the llm API route sets response_header_timeout to none ([efc0874](https://github.com/dryvist/tofu-proxmox/commit/efc087497f09b111b259b83eec2d3180e561e048))
* **ingress:** the llm API route sets response_header_timeout to none ([1ac5e75](https://github.com/dryvist/tofu-proxmox/commit/1ac5e755a08c16941ae03ec15f634c52b1e5c42c))
* **naming:** remove the guest naming guard ([b98e7ed](https://github.com/dryvist/tofu-proxmox/commit/b98e7ed3b4871f09b2ac24e904ff045d1dd8efef))
* **naming:** remove the guest naming guard — it blocks every apply ([42b9796](https://github.com/dryvist/tofu-proxmox/commit/42b9796f9153fc12e709bd58c84ac1c7a298a3ca))

## [3.20.0](https://github.com/dryvist/tofu-proxmox/compare/v3.19.0...v3.20.0) (2026-09-19)


### Features

* **proxmox-vm:** allow a disk to opt out of ZFS replication ([43d1bb8](https://github.com/dryvist/tofu-proxmox/commit/43d1bb8c44d8422437287e2a06dd400865d60612))
* **proxmox-vm:** allow a disk to opt out of ZFS replication ([c667f7b](https://github.com/dryvist/tofu-proxmox/commit/c667f7bda0ce3b91f294002ac19f77b055617f37))
* **vm:** optional memory hotplug with NUMA for reboot-free RAM raises ([4c8fa10](https://github.com/dryvist/tofu-proxmox/commit/4c8fa100b512d6f204c05fb071655e33f682603d))
* **vm:** optional memory hotplug with NUMA for reboot-free RAM raises ([c9f71f7](https://github.com/dryvist/tofu-proxmox/commit/c9f71f79ddd1891a3a41b25f28fa78d9a2ec549e))


### Bug Fixes

* **ci:** forward the router secrets to ai-pr-care with secrets: inherit ([6f68786](https://github.com/dryvist/tofu-proxmox/commit/6f687862f4508cc6c748e38f7dc236b2539a6b7d))
* **ci:** forward the router secrets to ai-pr-care with secrets: inherit ([341f096](https://github.com/dryvist/tofu-proxmox/commit/341f096fd1de31e3d0c4023c4c5f32d7322c5157))

## [3.19.0](https://github.com/dryvist/tofu-proxmox/compare/v3.18.0...v3.19.0) (2026-09-19)


### Features

* **ingress:** split LiteLLM router UI from API behind Authelia ([#1113](https://github.com/dryvist/tofu-proxmox/issues/1113)) ([47007e3](https://github.com/dryvist/tofu-proxmox/commit/47007e3f228b30d71e8eafd9b2d6fcb137566ef9))

## [3.18.0](https://github.com/dryvist/tofu-proxmox/compare/v3.17.0...v3.18.0) (2026-09-18)


### Features

* **ingress:** front the metrics store on the ingress zone ([#1112](https://github.com/dryvist/tofu-proxmox/issues/1112)) ([d9834df](https://github.com/dryvist/tofu-proxmox/commit/d9834dff61bff8dd5682a31e0b8118b5dc167516))

## [3.17.0](https://github.com/dryvist/tofu-proxmox/compare/v3.16.0...v3.17.0) (2026-09-15)


### Features

* **ingress:** token-authenticated push paths for gatus and healthchecks ([#1100](https://github.com/dryvist/tofu-proxmox/issues/1100)) ([29c1b9e](https://github.com/dryvist/tofu-proxmox/commit/29c1b9e8419e0afaa24310c96271b95b022d33de))
* **llm:** CPU LLM pool guests + scaler constants ([#1104](https://github.com/dryvist/tofu-proxmox/issues/1104)) ([cbb86ae](https://github.com/dryvist/tofu-proxmox/commit/cbb86ae3be55ac5a8173bef876a7396a1e6b81f1))
* **proxmox-stack:** add llm_router ai_log_ports entry ([#1103](https://github.com/dryvist/tofu-proxmox/issues/1103)) ([620de84](https://github.com/dryvist/tofu-proxmox/commit/620de8478a9d18f739e1d625b2880ed5c742a252))

## [3.16.0](https://github.com/dryvist/tofu-proxmox/compare/v3.15.0...v3.16.0) (2026-09-12)


### Features

* **firewall:** add MCP gateway LXC firewall rules and ingress route ([#1089](https://github.com/dryvist/tofu-proxmox/issues/1089)) ([ac7205b](https://github.com/dryvist/tofu-proxmox/commit/ac7205b0789024ff89a50de11902e97353b978c8))


### Bug Fixes

* **ci:** drop the empty with block from the release dispatch job ([#1096](https://github.com/dryvist/tofu-proxmox/issues/1096)) ([c393f21](https://github.com/dryvist/tofu-proxmox/commit/c393f21c8b23ce4311cde10c36e720b5b1f14691))

## [3.15.0](https://github.com/dryvist/tofu-proxmox/compare/v3.14.0...v3.15.0) (2026-09-11)


### Features

* **ingress:** publish llm UI url_path ([8ab69c7](https://github.com/dryvist/tofu-proxmox/commit/8ab69c7d5824c361d4b4715a3c4e851af523a527))
* **ingress:** publish llm UI url_path and human-UI audience ([91ffc64](https://github.com/dryvist/tofu-proxmox/commit/91ffc640b69857d1c67187916274aeb9744a832c))
* **ingress:** show the llm router as a human UI ([8806a92](https://github.com/dryvist/tofu-proxmox/commit/8806a923ed941cf6cb93e82e8a682e0d3e5423df))
* **naming:** enforce the guest node-digit naming law at plan time ([#1077](https://github.com/dryvist/tofu-proxmox/issues/1077)) ([b91744e](https://github.com/dryvist/tofu-proxmox/commit/b91744eac9238c593ae683233f93f7c702b2105d))


### Bug Fixes

* **schema:** close the node object so a mistyped logical_id fails loudly ([#1081](https://github.com/dryvist/tofu-proxmox/issues/1081)) ([789655f](https://github.com/dryvist/tofu-proxmox/commit/789655f977dc4d3403a8900b33e9b0abd40620fb))
* **scripts:** fail when the node name is unset instead of checking another node ([#1082](https://github.com/dryvist/tofu-proxmox/issues/1082)) ([c5f924e](https://github.com/dryvist/tofu-proxmox/commit/c5f924ee732224de89c22b13ef972a8b84b8b6e0))

## [3.14.0](https://github.com/dryvist/tofu-proxmox/compare/v3.13.0...v3.14.0) (2026-09-06)


### Features

* **startup:** add VM startup_order override and order tier-0 guests ([#1076](https://github.com/dryvist/tofu-proxmox/issues/1076)) ([a43b240](https://github.com/dryvist/tofu-proxmox/commit/a43b24044efda6060e9fbeace8641008c0f665cc))

## [3.13.0](https://github.com/dryvist/tofu-proxmox/compare/v3.12.0...v3.13.0) (2026-09-05)


### Features

* **phoenix:** declare the Arize Phoenix guest's ports, route and firewall ([#1069](https://github.com/dryvist/tofu-proxmox/issues/1069)) ([4cd9d2e](https://github.com/dryvist/tofu-proxmox/commit/4cd9d2e14b40d5efa69ffeb0949fe7bf7db6e02a))

## [3.12.0](https://github.com/dryvist/tofu-proxmox/compare/v3.11.0...v3.12.0) (2026-09-05)


### Features

* **clickhouse:** scaffold ports, tag-derived firewall rules, and log routing ([#1064](https://github.com/dryvist/tofu-proxmox/issues/1064)) ([64ee057](https://github.com/dryvist/tofu-proxmox/commit/64ee05733af7ef79bdf2c5fc4b796ca3c2811c71))
* **ingress:** add clean HTTPS routes for pbs, healthchecks, immich, zot, autobrr, idrac-kvm ([#1065](https://github.com/dryvist/tofu-proxmox/issues/1065)) ([110495c](https://github.com/dryvist/tofu-proxmox/commit/110495caa19c2e905383f9718076d30a8aaa5725))

## [3.11.0](https://github.com/dryvist/tofu-proxmox/compare/v3.10.0...v3.11.0) (2026-09-04)


### Features

* **ci:** add advisory local-review caller and repo checklist ([6712608](https://github.com/dryvist/tofu-proxmox/commit/6712608ae7f06a127ba6b192f8ce1dbfe2095dea))
* **status:** provision status guest for Gatus and Uptime Kuma ([3ef23ad](https://github.com/dryvist/tofu-proxmox/commit/3ef23adea455ab665f1a3792670dcca18b549621))
* **status:** status guest for Gatus and Uptime Kuma ([c93eb63](https://github.com/dryvist/tofu-proxmox/commit/c93eb635a7a63e7022a25449a58e9303ad8516fd))


### Bug Fixes

* ignore the conventional tofu plan filenames ([ad0c2fd](https://github.com/dryvist/tofu-proxmox/commit/ad0c2fd316bf4ca00f0b50fd1b31c635c2fe1cfa))

## [3.10.0](https://github.com/dryvist/tofu-proxmox/compare/v3.9.0...v3.10.0) (2026-09-03)


### Features

* **ai-log:** add semaphore Docker log-ingest port and Splunk index route ([#1047](https://github.com/dryvist/tofu-proxmox/issues/1047)) ([2bcef42](https://github.com/dryvist/tofu-proxmox/commit/2bcef42d1dc7bfaf25145a2e66b8bf17ae6b7efa))
* **containers:** allow an explicit startup order, overriding the VMID derivation ([#1053](https://github.com/dryvist/tofu-proxmox/issues/1053)) ([1baf837](https://github.com/dryvist/tofu-proxmox/commit/1baf837b9742f0395119b7d2b113deb539592e9c))
* **herdr:** declare the herdr guests, their HA, and a NixOS LXC template ([#1038](https://github.com/dryvist/tofu-proxmox/issues/1038)) ([d4d0610](https://github.com/dryvist/tofu-proxmox/commit/d4d0610e7218690aa33d9218aee50e3a7153eba6))
* **herdr:** point the example at the published LXC template asset ([#1049](https://github.com/dryvist/tofu-proxmox/issues/1049)) ([b52dd38](https://github.com/dryvist/tofu-proxmox/commit/b52dd38089091ac8d1aa7500d980ba8a38d97f67))

## [3.9.0](https://github.com/dryvist/tofu-proxmox/compare/v3.8.0...v3.9.0) (2026-08-31)


### Features

* **inventory:** declare HA replication partner and cluster roles ([ac19458](https://github.com/dryvist/tofu-proxmox/commit/ac19458a60dcf469c9003fd8d721da4239ec84c6))
* **inventory:** declare per-guest replication targets and node cluster roles ([ed46515](https://github.com/dryvist/tofu-proxmox/commit/ed4651510a2b32ecffd789398837468ea9b7a466))

## [3.8.0](https://github.com/dryvist/tofu-proxmox/compare/v3.7.1...v3.8.0) (2026-08-30)


### Features

* **observability:** declare the Grafana/VictoriaMetrics dashboard guest ([#1037](https://github.com/dryvist/tofu-proxmox/issues/1037)) ([ff9cfc9](https://github.com/dryvist/tofu-proxmox/commit/ff9cfc972958f885300cca3c20ba04f8f021b693))

## [3.7.1](https://github.com/dryvist/tofu-proxmox/compare/v3.7.0...v3.7.1) (2026-08-28)


### Bug Fixes

* **ingress:** give every route a distinct, non-empty description ([#1033](https://github.com/dryvist/tofu-proxmox/issues/1033)) ([2e07bf3](https://github.com/dryvist/tofu-proxmox/commit/2e07bf332130675eefa2e34ca324e3fccb417d74))

## [3.7.0](https://github.com/dryvist/tofu-proxmox/compare/v3.6.0...v3.7.0) (2026-08-28)


### Features

* **ingress:** tag every route with audience, section and description ([#1027](https://github.com/dryvist/tofu-proxmox/issues/1027)) ([4c73d24](https://github.com/dryvist/tofu-proxmox/commit/4c73d249d48498455aeba0b001080adbcad227d2))

## [3.6.0](https://github.com/dryvist/tofu-proxmox/compare/v3.5.0...v3.6.0) (2026-08-28)


### Features

* **ingress:** generate Hermes agent routes by tag; add Homepage and Glance ([#1023](https://github.com/dryvist/tofu-proxmox/issues/1023)) ([9424086](https://github.com/dryvist/tofu-proxmox/commit/9424086484613e65ab9c6a58629da6a739640936))
* **vms:** declare the Proxmox Backup Server guest in the example desired state ([#1017](https://github.com/dryvist/tofu-proxmox/issues/1017)) ([2d0d0a8](https://github.com/dryvist/tofu-proxmox/commit/2d0d0a840e926da895f1b68e5d50335c087785f1))

## [3.5.0](https://github.com/dryvist/tofu-proxmox/compare/v3.4.0...v3.5.0) (2026-08-27)


### Features

* **storage:** reject dataset quotas that exceed the pool's capacity ([#1018](https://github.com/dryvist/tofu-proxmox/issues/1018)) ([a7f6c18](https://github.com/dryvist/tofu-proxmox/commit/a7f6c18a5c58c06fe497a9d01369e8948a8bb4b5))

## [3.4.0](https://github.com/dryvist/tofu-proxmox/compare/v3.3.0...v3.4.0) (2026-08-24)


### Features

* **inventory:** publish Splunk's own disks with Proxmox-assigned names ([1bdf2ce](https://github.com/dryvist/tofu-proxmox/commit/1bdf2ce1105f344296dd4be39a267d6495454c54))

## [3.3.0](https://github.com/dryvist/tofu-proxmox/compare/v3.2.0...v3.3.0) (2026-08-24)


### Features

* **inventory:** publish each VM's datastore, and correct the schema-gate claim ([#1007](https://github.com/dryvist/tofu-proxmox/issues/1007)) ([a89f0ab](https://github.com/dryvist/tofu-proxmox/commit/a89f0ab025cb306c78a09c8f091b1852906444e9))
* **inventory:** publish every VM disk with the name Proxmox assigned ([#1009](https://github.com/dryvist/tofu-proxmox/issues/1009)) ([bc8726d](https://github.com/dryvist/tofu-proxmox/commit/bc8726d073f6a87e873475006177782ec12c2fb1))

## [3.2.0](https://github.com/dryvist/tofu-proxmox/compare/v3.1.0...v3.2.0) (2026-08-24)


### Features

* **inventory:** publish each container's effective datastore ([#1003](https://github.com/dryvist/tofu-proxmox/issues/1003)) ([bbca205](https://github.com/dryvist/tofu-proxmox/commit/bbca20582e291f99d951b14ae00b127af451b64f))


### Bug Fixes

* **storage:** publish a dataset's sparse flag instead of dropping it ([#1001](https://github.com/dryvist/tofu-proxmox/issues/1001)) ([6d30270](https://github.com/dryvist/tofu-proxmox/commit/6d30270c9bcb2c529ed8b674570e829b752cdaaf))
* **storage:** publish a pool's sparse flag, not just a dataset's ([#1002](https://github.com/dryvist/tofu-proxmox/issues/1002)) ([0989cb8](https://github.com/dryvist/tofu-proxmox/commit/0989cb8fe3296e354f8167429b84128f29943872))

## [3.1.0](https://github.com/dryvist/tofu-proxmox/compare/v3.0.0...v3.1.0) (2026-08-23)


### Features

* **inventory:** publish declared guest sizing for Nautobot ([#994](https://github.com/dryvist/tofu-proxmox/issues/994)) ([6fb590f](https://github.com/dryvist/tofu-proxmox/commit/6fb590f8ee59eca752521d6249a7820c0f8b6dc0))


### Bug Fixes

* **inventory:** publish sizing for every guest slice, not one at a time ([#996](https://github.com/dryvist/tofu-proxmox/issues/996)) ([b3e3b2f](https://github.com/dryvist/tofu-proxmox/commit/b3e3b2f39eb5f77bfaa0bdf8ccfed41dbefeca62))
* **inventory:** publish sizing for VMs, not only containers ([#995](https://github.com/dryvist/tofu-proxmox/issues/995)) ([5a6ed0d](https://github.com/dryvist/tofu-proxmox/commit/5a6ed0d49dc22c05db6a1abd64827a52b0a94174))

## [3.0.0](https://github.com/dryvist/tofu-proxmox/compare/v2.0.0...v3.0.0) (2026-08-22)


### ⚠ BREAKING CHANGES

* **storage:** node_storage.<node>.smb.managed_users entries take `secret_prefix` in place of `name` and `password_secret_env`.

### Features

* **stack:** reject container storage that its node does not offer ([#987](https://github.com/dryvist/tofu-proxmox/issues/987)) ([1636d7a](https://github.com/dryvist/tofu-proxmox/commit/1636d7a888da857179294d4c158123ff550b9f8d))
* **storage:** name SMB accounts by role, never by login name ([#988](https://github.com/dryvist/tofu-proxmox/issues/988)) ([8813af8](https://github.com/dryvist/tofu-proxmox/commit/8813af80c7b7655431e5847e66ce7cee0c464314))

## [2.0.0](https://github.com/dryvist/tofu-proxmox/compare/v1.92.0...v2.0.0) (2026-08-22)


### ⚠ BREAKING CHANGES

* **storage:** ansible_inventory no longer exposes host_services.

### Features

* **storage:** retire host_services in favour of per-dataset SMB shares ([#982](https://github.com/dryvist/tofu-proxmox/issues/982)) ([572dbc2](https://github.com/dryvist/tofu-proxmox/commit/572dbc2d590a9513fc9619a47d4226b54af7819a))

## [1.92.0](https://github.com/dryvist/tofu-proxmox/compare/v1.91.0...v1.92.0) (2026-08-22)


### Features

* **storage:** declare SMB shares on the datasets they serve ([#977](https://github.com/dryvist/tofu-proxmox/issues/977)) ([f14b13d](https://github.com/dryvist/tofu-proxmox/commit/f14b13dfb56098fd5c2a424ba6fda1bf0c92e9e7))

## [1.91.0](https://github.com/dryvist/tofu-proxmox/compare/v1.90.2...v1.91.0) (2026-08-21)


### Features

* **storage:** declare ZFS module params, pool properties, and vdev topology ([#972](https://github.com/dryvist/tofu-proxmox/issues/972)) ([3c82944](https://github.com/dryvist/tofu-proxmox/commit/3c82944ec27b2305ced7c243acab926209157fb6))

## [1.90.2](https://github.com/dryvist/tofu-proxmox/compare/v1.90.1...v1.90.2) (2026-08-16)


### Bug Fixes

* **serving:** correct concurrency-4 comment to a memory-budget justification ([#962](https://github.com/dryvist/tofu-proxmox/issues/962)) ([72f0632](https://github.com/dryvist/tofu-proxmox/commit/72f0632b8a1b5a52c2e4c4958b884f0237616367))
* **serving:** revert llm_concurrency to 2 ([#965](https://github.com/dryvist/tofu-proxmox/issues/965)) ([3e20e8c](https://github.com/dryvist/tofu-proxmox/commit/3e20e8c24e335d8ac4f328a36de47eeda60daf4d))

## [1.90.1](https://github.com/dryvist/tofu-proxmox/compare/v1.90.0...v1.90.1) (2026-08-16)


### Bug Fixes

* **ci:** derive the module test suite set and run it in pre-commit too ([#958](https://github.com/dryvist/tofu-proxmox/issues/958)) ([d77be96](https://github.com/dryvist/tofu-proxmox/commit/d77be967e91ad0d314fff94482d90ad880d59b01))
* **serving:** raise LLM serving concurrency ceiling to 4 ([#960](https://github.com/dryvist/tofu-proxmox/issues/960)) ([ffed119](https://github.com/dryvist/tofu-proxmox/commit/ffed119da55021a99d9c2405adb7ec071bf345af))

## [1.90.0](https://github.com/dryvist/tofu-proxmox/compare/v1.89.0...v1.90.0) (2026-08-15)


### Features

* **docling:** add a docling-serve guest for document extraction ([#951](https://github.com/dryvist/tofu-proxmox/issues/951)) ([7d737ec](https://github.com/dryvist/tofu-proxmox/commit/7d737ec795783d9120c1df9e94ab0e3df4e6f39d))
* **homarr:** add firewall, port constant and ingress route for a homarr guest ([#952](https://github.com/dryvist/tofu-proxmox/issues/952)) ([09e748e](https://github.com/dryvist/tofu-proxmox/commit/09e748e130808f5ee3575cbd6f3e7ebe634520aa))

## [1.89.0](https://github.com/dryvist/tofu-proxmox/compare/v1.88.0...v1.89.0) (2026-08-14)


### Features

* **iso:** serve install media from a configurable object prefix ([#941](https://github.com/dryvist/tofu-proxmox/issues/941)) ([9784431](https://github.com/dryvist/tofu-proxmox/commit/9784431749ec02ebfb49d0ff50e666dd16f19f3e))


### Bug Fixes

* **containers:** include volume mount points in backups by default ([#942](https://github.com/dryvist/tofu-proxmox/issues/942)) ([4dd5535](https://github.com/dryvist/tofu-proxmox/commit/4dd55354a60697e2e42547ec277e6870209b460d))

## [1.88.0](https://github.com/dryvist/tofu-proxmox/compare/v1.87.0...v1.88.0) (2026-08-14)


### Features

* **nodes:** publish a node's inventory-system device name ([#937](https://github.com/dryvist/tofu-proxmox/issues/937)) ([b86e7e7](https://github.com/dryvist/tofu-proxmox/commit/b86e7e76e9c7124bb577f22487e9345ad0e9f897))

## [1.87.0](https://github.com/dryvist/tofu-proxmox/compare/v1.86.2...v1.87.0) (2026-08-14)


### Features

* **inventory:** publish every guest's MAC, not only DHCP-first ones ([#931](https://github.com/dryvist/tofu-proxmox/issues/931)) ([f6f2ff3](https://github.com/dryvist/tofu-proxmox/commit/f6f2ff3ff62c888295015df22ad18147af56f465))

## [1.86.2](https://github.com/dryvist/tofu-proxmox/compare/v1.86.1...v1.86.2) (2026-08-12)


### Bug Fixes

* **inventory:** mark guest_domain nonsensitive to unblock ansible_inventory ([53442a1](https://github.com/dryvist/tofu-proxmox/commit/53442a15370abb7b8211675353dc943c36a18d72))
* **inventory:** mark guest_domain nonsensitive to unblock ansible_inventory ([07c2737](https://github.com/dryvist/tofu-proxmox/commit/07c27376c149536a71110d03219154e9d0c59652))

## [1.86.1](https://github.com/dryvist/tofu-proxmox/compare/v1.86.0...v1.86.1) (2026-08-11)


### Bug Fixes

* **dns:** publish DHCP-first guests under their VLAN's real DNS domain ([ff758d2](https://github.com/dryvist/tofu-proxmox/commit/ff758d2c456fe309e8e2ceba5c5392489d086cde))
* **dns:** publish DHCP-first guests under their VLAN's real DNS domain ([dd3f7a2](https://github.com/dryvist/tofu-proxmox/commit/dd3f7a2bf2da66af19eb43b9a6aaf7a7b2ed0c09))

## [1.86.0](https://github.com/dryvist/tofu-proxmox/compare/v1.85.1...v1.86.0) (2026-08-07)


### Features

* **vm:** let a guest declare that only an operator starts it ([#902](https://github.com/dryvist/tofu-proxmox/issues/902)) ([d98b7ec](https://github.com/dryvist/tofu-proxmox/commit/d98b7ec11ad454fb543e85ff9714e3a47c862bd9))

## [1.85.1](https://github.com/dryvist/tofu-proxmox/compare/v1.85.0...v1.85.1) (2026-08-07)


### Bug Fixes

* **iso:** drop the answer-ISO resource and import that block every plan ([#897](https://github.com/dryvist/tofu-proxmox/issues/897)) ([bfada62](https://github.com/dryvist/tofu-proxmox/commit/bfada62aea90a4afece842505e5af45a4c9e3ac0))

## [1.85.0](https://github.com/dryvist/tofu-proxmox/compare/v1.84.0...v1.85.0) (2026-08-07)


### Features

* **ai-log:** port allocation for seven AI Docker service log routes ([89ac886](https://github.com/dryvist/tofu-proxmox/commit/89ac886fe38f3d568433c809f126a20810b24f3c))

## [1.84.0](https://github.com/dryvist/tofu-proxmox/compare/v1.83.2...v1.84.0) (2026-08-06)


### Features

* **constants:** raise serving.llm_concurrency to 2 ([d795d44](https://github.com/dryvist/tofu-proxmox/commit/d795d44dc7d022a8adc12a4d5aabfc77122e319b))
* **constants:** raise serving.llm_concurrency to 2 ([3b396e7](https://github.com/dryvist/tofu-proxmox/commit/3b396e79aacea3f98da88d7c1df356142395a53b))

## [1.83.2](https://github.com/dryvist/tofu-proxmox/compare/v1.83.1...v1.83.2) (2026-08-06)


### Bug Fixes

* **infra:** explicit depends_on for iso downloads ([#880](https://github.com/dryvist/tofu-proxmox/issues/880)) ([b88e299](https://github.com/dryvist/tofu-proxmox/commit/b88e2994a995596f23a95dbe778a49b9c07fc6fd))

## [1.83.1](https://github.com/dryvist/tofu-proxmox/compare/v1.83.0...v1.83.1) (2026-08-05)


### Bug Fixes

* **vm:** handle null user_account gracefully for Windows VMs ([#871](https://github.com/dryvist/tofu-proxmox/issues/871)) ([a2c454c](https://github.com/dryvist/tofu-proxmox/commit/a2c454c203a6d9006f68b4e1c532dfead3a331e6))

## [1.83.0](https://github.com/dryvist/tofu-proxmox/compare/v1.82.0...v1.83.0) (2026-08-05)


### Features

* add Windows VM support and 3 VDI instances ([afd57da](https://github.com/dryvist/tofu-proxmox/commit/afd57da2464967c7cff0abf2d4ef35d300676d4f))
* add Windows VM support and VDI instances ([c32e95c](https://github.com/dryvist/tofu-proxmox/commit/c32e95c00283cdf68dd11fbf4d346d74710e5bbb))


### Bug Fixes

* **firewall:** move the OTLP ingest accept to the tier that terminates it ([#866](https://github.com/dryvist/tofu-proxmox/issues/866)) ([9e7b560](https://github.com/dryvist/tofu-proxmox/commit/9e7b5609ab8cbda231f68b111460a2418d05be3d))

## [1.82.0](https://github.com/dryvist/tofu-proxmox/compare/v1.81.0...v1.82.0) (2026-08-05)


### Features

* **imports:** adopt the untracked live Traefik ingress container ([6e25e5b](https://github.com/dryvist/tofu-proxmox/commit/6e25e5ba965f74895f4b37353b4dbb25f4e9f168))
* **imports:** populate node_services.traefik and import the running ingress guest ([ddf16e0](https://github.com/dryvist/tofu-proxmox/commit/ddf16e06a649c2ff8adbc1ded64755346e9d918c))

## [1.81.0](https://github.com/dryvist/tofu-proxmox/compare/v1.80.0...v1.81.0) (2026-08-04)


### Features

* **imports:** adopt the untracked live DNS container under its own identity ([26b6a75](https://github.com/dryvist/tofu-proxmox/commit/26b6a7505192ac0e1cd0dc34c8af1fbffe2720d7))

## [1.80.0](https://github.com/dryvist/tofu-proxmox/compare/v1.79.0...v1.80.0) (2026-08-04)


### Features

* **firewall:** allow outbound HTTPS from object-storage containers ([d139fb3](https://github.com/dryvist/tofu-proxmox/commit/d139fb3dd3cfcc7ae11a7952bb2e472a2cbf3fb2))
* **inventory:** publish the desired-state fingerprint into the artifact ([#856](https://github.com/dryvist/tofu-proxmox/issues/856)) ([b47efcd](https://github.com/dryvist/tofu-proxmox/commit/b47efcd538151feffd751175c38dd22afe81454b))

## [1.79.0](https://github.com/dryvist/tofu-proxmox/compare/v1.78.0...v1.79.0) (2026-08-04)


### Features

* **imports:** adopt relocated guests and resolve ids from the merged map ([#850](https://github.com/dryvist/tofu-proxmox/issues/850)) ([1e616e4](https://github.com/dryvist/tofu-proxmox/commit/1e616e4fc4dfa1635a593b3f40de0546ea00ad0b))

## [1.78.0](https://github.com/dryvist/tofu-proxmox/compare/v1.77.2...v1.78.0) (2026-08-03)


### Features

* **deployment:** add static file web host guest and SSO-gated route ([#845](https://github.com/dryvist/tofu-proxmox/issues/845)) ([973f5d7](https://github.com/dryvist/tofu-proxmox/commit/973f5d72065e2574f9a5a3564bad163c39eb983e))

## [1.77.2](https://github.com/dryvist/tofu-proxmox/compare/v1.77.1...v1.77.2) (2026-08-03)


### Bug Fixes

* adopt nautobot after an HA relocation ([#840](https://github.com/dryvist/tofu-proxmox/issues/840)) ([00b1d76](https://github.com/dryvist/tofu-proxmox/commit/00b1d768c915641d337d31fa53f66b4354f17cd9))

## [1.77.1](https://github.com/dryvist/tofu-proxmox/compare/v1.77.0...v1.77.1) (2026-08-03)


### Bug Fixes

* adopt the vikunja container into state ([#835](https://github.com/dryvist/tofu-proxmox/issues/835)) ([59a5314](https://github.com/dryvist/tofu-proxmox/commit/59a53143867db90f6d8e4aee26cdb0bff3752157))

## [1.77.0](https://github.com/dryvist/tofu-proxmox/compare/v1.76.8...v1.77.0) (2026-08-03)


### Features

* **constants:** publish the heavy-tier serving host identity ([#827](https://github.com/dryvist/tofu-proxmox/issues/827)) ([07812dd](https://github.com/dryvist/tofu-proxmox/commit/07812dd2600d4a0d5b6d79d7c548e1c62d6f2a12))
* **firewall:** admit the LLM router pool's shared spend store ([#829](https://github.com/dryvist/tofu-proxmox/issues/829)) ([9b9c3c9](https://github.com/dryvist/tofu-proxmox/commit/9b9c3c925ed16b6375f9bc7d1406d3dcc5efc977))

## [1.76.8](https://github.com/dryvist/tofu-proxmox/compare/v1.76.7...v1.76.8) (2026-08-02)


### Bug Fixes

* **ci:** guard ci-fix.yml against fork-origin workflow_run privilege escalation ([#822](https://github.com/dryvist/tofu-proxmox/issues/822)) ([2679c1b](https://github.com/dryvist/tofu-proxmox/commit/2679c1b2650882f7edf70fe8e58ea924f66c4d7b))

## [1.76.7](https://github.com/dryvist/tofu-proxmox/compare/v1.76.6...v1.76.7) (2026-08-02)


### Bug Fixes

* **constants:** add serving.llm_concurrency as the single source of truth ([#817](https://github.com/dryvist/tofu-proxmox/issues/817)) ([b9e5dda](https://github.com/dryvist/tofu-proxmox/commit/b9e5dda4b22839ca4d2dd6f9f65d2f07c8039fb9))

## [1.76.6](https://github.com/dryvist/tofu-proxmox/compare/v1.76.5...v1.76.6) (2026-07-31)


### Bug Fixes

* **state:** adopt nautobot and vikunja instead of planning failing creates ([#810](https://github.com/dryvist/tofu-proxmox/issues/810)) ([b7e4c2a](https://github.com/dryvist/tofu-proxmox/commit/b7e4c2aab694e980b16ca9b54d9f3b1222241a74))
* **vms:** let a node_name change migrate a VM instead of destroying it ([#812](https://github.com/dryvist/tofu-proxmox/issues/812)) ([0d726e5](https://github.com/dryvist/tofu-proxmox/commit/0d726e5a983100b509c5b31cb9e6692a27fdd9a1))

## [1.76.5](https://github.com/dryvist/tofu-proxmox/compare/v1.76.4...v1.76.5) (2026-07-31)


### Bug Fixes

* **checks:** convert both advisory check blocks to hard plan failures ([#802](https://github.com/dryvist/tofu-proxmox/issues/802)) ([794849b](https://github.com/dryvist/tofu-proxmox/commit/794849bda37a0758c5e24bb7f652dee34bd9a86d))

## [1.76.4](https://github.com/dryvist/tofu-proxmox/compare/v1.76.3...v1.76.4) (2026-07-31)


### Bug Fixes

* **addressing:** delete reserved_host — a lease is the only authority for a leased address ([#791](https://github.com/dryvist/tofu-proxmox/issues/791)) ([a89e66c](https://github.com/dryvist/tofu-proxmox/commit/a89e66cb1c8566eeb5dcf1218dfc52afa33497fc))
* **node-services:** fail the plan on a per_node key that names no known node ([#801](https://github.com/dryvist/tofu-proxmox/issues/801)) ([bdaf493](https://github.com/dryvist/tofu-proxmox/commit/bdaf493f3e991b96ad208cc963a4e5eda32a322d))
* **node-services:** stop emitting reserved_host — the schema no longer declares it ([#800](https://github.com/dryvist/tofu-proxmox/issues/800)) ([846348c](https://github.com/dryvist/tofu-proxmox/commit/846348c57d1faca71702dbc1201ae515badadef0))

## [1.76.3](https://github.com/dryvist/tofu-proxmox/compare/v1.76.2...v1.76.3) (2026-07-31)


### Bug Fixes

* **node-services:** emit one object shape, and the reserved_host dhcp requires ([#796](https://github.com/dryvist/tofu-proxmox/issues/796)) ([793867e](https://github.com/dryvist/tofu-proxmox/commit/793867e4c86a33d948b411d7544bb016212f27a2))
* **node-services:** honour the commissioned default so the generator is usable ([#794](https://github.com/dryvist/tofu-proxmox/issues/794)) ([1e21ce5](https://github.com/dryvist/tofu-proxmox/commit/1e21ce5160b4925e2843d88231b2363676bc26fb))

## [1.76.2](https://github.com/dryvist/tofu-proxmox/compare/v1.76.1...v1.76.2) (2026-07-30)


### Bug Fixes

* **openbao:** generate voters with a DHCP reservation, not a baked-in address ([#784](https://github.com/dryvist/tofu-proxmox/issues/784)) ([8ff414e](https://github.com/dryvist/tofu-proxmox/commit/8ff414e167aa543ac52805210c0b0fda618b6fcf))

## [1.76.1](https://github.com/dryvist/tofu-proxmox/compare/v1.76.0...v1.76.1) (2026-07-29)


### Bug Fixes

* **checks:** drop the storage-protection check, it contradicts stated policy ([#780](https://github.com/dryvist/tofu-proxmox/issues/780)) ([e098536](https://github.com/dryvist/tofu-proxmox/commit/e0985360889c39dba81ae6f6c13e5c93ce578296))

## [1.76.0](https://github.com/dryvist/tofu-proxmox/compare/v1.75.1...v1.76.0) (2026-07-29)


### Features

* **syslog:** add a hypervisor-health family instead of widening the os index ([6ea90e9](https://github.com/dryvist/tofu-proxmox/commit/6ea90e9605bee152fb75f1049c638a36a0815b65))
* **syslog:** add a hypervisor-health family instead of widening the os index ([0eea655](https://github.com/dryvist/tofu-proxmox/commit/0eea655d3e98c360a856de4637236b063c30f4f8))

## [1.75.1](https://github.com/dryvist/tofu-proxmox/compare/v1.75.0...v1.75.1) (2026-07-29)


### Bug Fixes

* **containers:** default LXC swap to the container's memory cap ([a6c3b70](https://github.com/dryvist/tofu-proxmox/commit/a6c3b700e94cc57a9a99633020595d02822444fb))
* **containers:** default LXC swap to the container's memory cap ([8127127](https://github.com/dryvist/tofu-proxmox/commit/8127127dfa08132cb5cfe07308b9727bcdaedaab))

## [1.75.0](https://github.com/dryvist/tofu-proxmox/compare/v1.74.0...v1.75.0) (2026-07-29)


### Features

* **firewall:** ai-proxied agent-pool profile behind a Squid egress chokepoint ([#753](https://github.com/dryvist/tofu-proxmox/issues/753)) ([6af9281](https://github.com/dryvist/tofu-proxmox/commit/6af92812ffb471c5f87ebf27bf948a1402c2a411))


### Bug Fixes

* **container:** ignore the whole user_account block, not just its attributes ([#756](https://github.com/dryvist/tofu-proxmox/issues/756)) ([bc7d500](https://github.com/dryvist/tofu-proxmox/commit/bc7d500da1b078c48883a56ea835e01dc6156999))

## [1.74.0](https://github.com/dryvist/tofu-proxmox/compare/v1.73.2...v1.74.0) (2026-07-27)


### Features

* **firewall:** add ai-github egress profile for headless AI runner ([#733](https://github.com/dryvist/tofu-proxmox/issues/733)) ([06a3084](https://github.com/dryvist/tofu-proxmox/commit/06a30848684cb117f8c9c4640202c215d6f11627))
* **firewall:** add ai-terrakube and ai-full-net egress profiles ([#735](https://github.com/dryvist/tofu-proxmox/issues/735)) ([ffa164b](https://github.com/dryvist/tofu-proxmox/commit/ffa164bfa58f25a71d56b332c4581a1a345e2ffc))
* **ingress:** add otel route fronting Cribl Stream OTLP trace ingest ([#743](https://github.com/dryvist/tofu-proxmox/issues/743)) ([cc018f6](https://github.com/dryvist/tofu-proxmox/commit/cc018f60663659dc5724ce1000a99f564706ac5c))
* **ingress:** add secure shared-host UI routes ([#729](https://github.com/dryvist/tofu-proxmox/issues/729)) ([a0c856b](https://github.com/dryvist/tofu-proxmox/commit/a0c856bc217562f6067b58a379a307e68b19ed39))
* **ingress:** SSO-gated Kanban board route for the Hermes task store ([#741](https://github.com/dryvist/tofu-proxmox/issues/741)) ([56f0c54](https://github.com/dryvist/tofu-proxmox/commit/56f0c5468db45d027eeadb0d65085c44b7f47c95))
* **main:** agentgateway MCP-fabric HA — second node_services consumer + pooled routes ([#738](https://github.com/dryvist/tofu-proxmox/issues/738)) ([e212543](https://github.com/dryvist/tofu-proxmox/commit/e2125431d96a0c75296ab5f3f196e893b499b09a))
* **main:** generic per-node (DaemonSet-style) service expansion, Traefik first consumer ([#737](https://github.com/dryvist/tofu-proxmox/issues/737)) ([ede93c1](https://github.com/dryvist/tofu-proxmox/commit/ede93c1d74ef3240245a4ea3c277cf5fb5d83491))
* **splunk:** declare Splunk-native HA cluster VMs ([#739](https://github.com/dryvist/tofu-proxmox/issues/739)) ([26d4572](https://github.com/dryvist/tofu-proxmox/commit/26d45721bbc26f6e745bd3a0f689a787793b56f8))


### Bug Fixes

* **firewall:** shorten ai-terrakube egress group name to Proxmox 18-char limit ([#736](https://github.com/dryvist/tofu-proxmox/issues/736)) ([9a1349d](https://github.com/dryvist/tofu-proxmox/commit/9a1349d4ad980d622ddf787e25262c4fc5250e15))
* **ingress:** address the OpenBao HA pool by FQDN, not a bare IP ([#748](https://github.com/dryvist/tofu-proxmox/issues/748)) ([e4b55b1](https://github.com/dryvist/tofu-proxmox/commit/e4b55b1954f0e99b5a17386df4062c9850a1eb71))
* **splunk:** disable block backup on fast-splunk tier, correct docs ([#744](https://github.com/dryvist/tofu-proxmox/issues/744)) ([8a3f221](https://github.com/dryvist/tofu-proxmox/commit/8a3f221d1acd4d0d0a666fad1f3d10903120ee80))

## [1.73.2](https://github.com/dryvist/tofu-proxmox/compare/v1.73.1...v1.73.2) (2026-07-20)


### Bug Fixes

* **startup:** derive guest boot order from VMID instead of startup_tier ([#720](https://github.com/dryvist/tofu-proxmox/issues/720)) ([fd4faac](https://github.com/dryvist/tofu-proxmox/commit/fd4faac0a097fff2859209de020f260ec484785b))
* **startup:** order guest boot by dependency tier, not VMID ([#719](https://github.com/dryvist/tofu-proxmox/issues/719)) ([f05e99d](https://github.com/dryvist/tofu-proxmox/commit/f05e99d7d62e362815e174041fb5015ec0048b6e))

## [1.73.1](https://github.com/dryvist/tofu-proxmox/compare/v1.73.0...v1.73.1) (2026-07-20)


### Bug Fixes

* **ci:** pass OPENAI_API_KEY through to the shared AI workflows ([#711](https://github.com/dryvist/tofu-proxmox/issues/711)) ([778cd66](https://github.com/dryvist/tofu-proxmox/commit/778cd66cc141bc519933f9bc7b7736323c16cb4c))

## [1.73.0](https://github.com/dryvist/tofu-proxmox/compare/v1.72.0...v1.73.0) (2026-07-20)


### Features

* **proxmox-stack:** route hermes agent logs to dedicated hermes index ([#705](https://github.com/dryvist/tofu-proxmox/issues/705)) ([ec201d8](https://github.com/dryvist/tofu-proxmox/commit/ec201d8fa5c2b90c9009668e1a6558e6b891ed93))

## [1.72.0](https://github.com/dryvist/tofu-proxmox/compare/v1.71.0...v1.72.0) (2026-07-20)


### Features

* **splunk:** declare fast-splunk/bulk-splunk storage tiers ([33cdfe3](https://github.com/dryvist/tofu-proxmox/commit/33cdfe3af71268aff414c3496e3b0ecfd9ff0c3e))


### Bug Fixes

* **dns:** derive resolver list from all technitium nodes, drop pi-hole ([#696](https://github.com/dryvist/tofu-proxmox/issues/696)) ([d104725](https://github.com/dryvist/tofu-proxmox/commit/d10472587e8d0b701289ec76a744a589ab4288e6))
* **openbao:** route ingress to the active peer only (drop standbyok) ([#700](https://github.com/dryvist/tofu-proxmox/issues/700)) ([80f6698](https://github.com/dryvist/tofu-proxmox/commit/80f6698f57b87bb1887833ff295086fb5fdfb21e))

## [1.71.0](https://github.com/dryvist/tofu-proxmox/compare/v1.70.0...v1.71.0) (2026-07-17)


### Features

* **container:** set guest DNS to the homelab resolvers, not the node's upstream ([#689](https://github.com/dryvist/tofu-proxmox/issues/689)) ([8d2464c](https://github.com/dryvist/tofu-proxmox/commit/8d2464c2e75c677b3f58f9fc02ecb77be5620771))

## [1.70.0](https://github.com/dryvist/tofu-proxmox/compare/v1.69.0...v1.70.0) (2026-07-17)


### Features

* **ssh:** retire the ansible-guest private-key copy (null_resource) ([#683](https://github.com/dryvist/tofu-proxmox/issues/683)) ([2e57d2a](https://github.com/dryvist/tofu-proxmox/commit/2e57d2a757458b4252ad09b888968667749f4721))


### Bug Fixes

* **ingress:** explicit sso flags on hindsight routes ([#680](https://github.com/dryvist/tofu-proxmox/issues/680)) ([9986c79](https://github.com/dryvist/tofu-proxmox/commit/9986c790d9f027412525d0011520063fa9a41d15))

## [1.69.0](https://github.com/dryvist/tofu-proxmox/compare/v1.68.1...v1.69.0) (2026-07-17)


### Features

* add Hindsight agent-memory service (constants, ingress pool, firewall) ([#675](https://github.com/dryvist/tofu-proxmox/issues/675)) ([70344b4](https://github.com/dryvist/tofu-proxmox/commit/70344b44b5d726d46ddd78805c68fa21d3bf2cb9))
* **ingress:** Authelia SSO guest, portal route, per-route sso gate flag ([#677](https://github.com/dryvist/tofu-proxmox/issues/677)) ([d70f851](https://github.com/dryvist/tofu-proxmox/commit/d70f85139d9d5c542c19d512d7834da0aab68fe2))

## [1.68.1](https://github.com/dryvist/tofu-proxmox/compare/v1.68.0...v1.68.1) (2026-07-16)


### Bug Fixes

* **vm:** clamp startup order at 0 for 6-digit VMIDs ([#668](https://github.com/dryvist/tofu-proxmox/issues/668)) ([2ecda6c](https://github.com/dryvist/tofu-proxmox/commit/2ecda6c7f48ca5f53bcf39b0d2f54e1c6d6ffc57))

## [1.68.0](https://github.com/dryvist/tofu-proxmox/compare/v1.67.2...v1.68.0) (2026-07-16)


### Features

* **deployment:** add apps-tier primary Postgres LXC (postgres-apps) ([#662](https://github.com/dryvist/tofu-proxmox/issues/662)) ([a76a4a0](https://github.com/dryvist/tofu-proxmox/commit/a76a4a087cac2049829693e20ff8c74d15dffdcd))
* **infra:** deploy Zammad in HA configuration and define multi-instance naming scheme ([46190a0](https://github.com/dryvist/tofu-proxmox/commit/46190a0c2693b2910b336850c9d7c618fce03bb9))

## [1.67.2](https://github.com/dryvist/tofu-proxmox/compare/v1.67.1...v1.67.2) (2026-07-14)


### Bug Fixes

* **vault:** set skip_child_token to true on vault providers ([#651](https://github.com/dryvist/tofu-proxmox/issues/651)) ([29c2d2d](https://github.com/dryvist/tofu-proxmox/commit/29c2d2d02e7cb5406336b7c81517c27768cb71c6))

## [1.67.1](https://github.com/dryvist/tofu-proxmox/compare/v1.67.0...v1.67.1) (2026-07-14)


### Bug Fixes

* add outbound_http rules to fix TLS connection hangs on Traefik backends ([a7ada6d](https://github.com/dryvist/tofu-proxmox/commit/a7ada6d33c957ba85e12124eb9f61c54134791cb))
* add outbound_http to fix Traefik backend timeouts ([238bb2e](https://github.com/dryvist/tofu-proxmox/commit/238bb2e9c1762ff26bc21fcd85ac2a092715ce0d))
* add outbound_https rule to vikunja firewall to prevent 504 timeout on OIDC requests ([8fe638b](https://github.com/dryvist/tofu-proxmox/commit/8fe638bff34ae86f7d7c8c183f7b314d4a0b4d45))

## [1.67.0](https://github.com/dryvist/tofu-proxmox/compare/v1.66.0...v1.67.0) (2026-07-13)


### Features

* **firewall:** allow OpenBao HTTPS egress ([#634](https://github.com/dryvist/tofu-proxmox/issues/634)) ([6238ce8](https://github.com/dryvist/tofu-proxmox/commit/6238ce819fed709637dc46eb30bda0220ae99e70))

## [1.66.0](https://github.com/dryvist/tofu-proxmox/compare/v1.65.1...v1.66.0) (2026-07-12)


### Features

* add zammad ITSM LXC shell (605020) with firewall + ingress ([5d88f2f](https://github.com/dryvist/tofu-proxmox/commit/5d88f2f3083fe2550da1f77427f6b4314aff95a3))
* add zammad ITSM LXC shell (605020) with firewall + ingress ([c53a3e5](https://github.com/dryvist/tofu-proxmox/commit/c53a3e5b0d0e963e03b828d7e5d8e54e46960950))
* **agentgateway:** split metrics port (15020) + mcp ingress front door ([#620](https://github.com/dryvist/tofu-proxmox/issues/620)) ([536d582](https://github.com/dryvist/tofu-proxmox/commit/536d582ad0682e596d206fe9fbb6cf6bf900e085))
* **constants:** llm_night_api port for the night-cluster endpoint ([24b8d45](https://github.com/dryvist/tofu-proxmox/commit/24b8d457b2b93c6d46055e0581aeeb96f19efaa7))
* enable entire session capture (local-only) ([#616](https://github.com/dryvist/tofu-proxmox/issues/616)) ([ca01ba3](https://github.com/dryvist/tofu-proxmox/commit/ca01ba377fc0f48b2f4851448fc1d0c9dfd83ce7))
* **hermes:** inbound webhook port, firewall SG, and Traefik ingress ([#626](https://github.com/dryvist/tofu-proxmox/issues/626)) ([1e4640f](https://github.com/dryvist/tofu-proxmox/commit/1e4640f1fb1889da49bbfe758ca2a7f2aec8f077))
* **hermes:** job-submission API port, firewall rule, and Traefik ingress ([#627](https://github.com/dryvist/tofu-proxmox/issues/627)) ([76729f0](https://github.com/dryvist/tofu-proxmox/commit/76729f0d4c080d57c57e1c8ec590019739078f05))
* **nautobot:** wire Nautobot + shared Postgres guests and stamp inventory schema_version ([#617](https://github.com/dryvist/tofu-proxmox/issues/617)) ([5d2d6c0](https://github.com/dryvist/tofu-proxmox/commit/5d2d6c05162d062bb5361b65541c9253b1ba8442))
* **vault-secrets:** seed secret/apps/zammad via apps-seed AppRole ([9a2988a](https://github.com/dryvist/tofu-proxmox/commit/9a2988a44bcd4f0ce6d308c2bbc806e658f85dab))
* **vault-secrets:** seed secret/apps/zammad via apps-seed AppRole ([36be890](https://github.com/dryvist/tofu-proxmox/commit/36be89089d6e9fd92c80e1bc6965e7c05f2e2ea6))
* **vikunja:** wire vikunja LXC firewall, ingress, and service port ([#619](https://github.com/dryvist/tofu-proxmox/issues/619)) ([2b8141e](https://github.com/dryvist/tofu-proxmox/commit/2b8141eb434fdfa474e6e66eb8da9c76eb4a0639))


### Bug Fixes

* keep firewall test + main.tf green for zammad addition ([0eb3981](https://github.com/dryvist/tofu-proxmox/commit/0eb398120895dd19ae83d88aeb54f4a0d9dd9bb0))
* **vault-secrets:** skip child token for least-privilege AppRole ([408d17a](https://github.com/dryvist/tofu-proxmox/commit/408d17a7699837153161548e0e06358d289ea3c5))
* **vault-secrets:** skip child token for least-privilege AppRole ([02d1b2e](https://github.com/dryvist/tofu-proxmox/commit/02d1b2e7b1ccf95306e70adaa59c268dc739aefb)), closes [#138](https://github.com/dryvist/tofu-proxmox/issues/138)
* **vault-secrets:** vault provider 5.10 compat and postgres tag scope ([b23b7cd](https://github.com/dryvist/tofu-proxmox/commit/b23b7cd72b1693f1228bfd62b4679dc03a50ab8f))

## [1.65.1](https://github.com/dryvist/terraform-proxmox/compare/v1.65.0...v1.65.1) (2026-07-08)


### Bug Fixes

* **firewall:** attach ai-log-ingest accepts to the Cribl Stream backends ([#597](https://github.com/dryvist/terraform-proxmox/issues/597)) ([bdb145b](https://github.com/dryvist/terraform-proxmox/commit/bdb145b4ce37ae3313aade62e5f02deb81466b72))

## [1.65.0](https://github.com/dryvist/terraform-proxmox/compare/v1.64.0...v1.65.0) (2026-07-08)


### Features

* **network:** media tier to VLAN 70 — complete the VMID/VLAN tier alignment ([#595](https://github.com/dryvist/terraform-proxmox/issues/595)) ([a3a5e19](https://github.com/dryvist/terraform-proxmox/commit/a3a5e194b0460293593578e3fa7961e3671090d1))

## [1.64.0](https://github.com/dryvist/terraform-proxmox/compare/v1.63.0...v1.64.0) (2026-07-08)


### Features

* **firewall:** DROP/DROP guest companions for the LAN-only media tier ([#592](https://github.com/dryvist/terraform-proxmox/issues/592)) ([770b075](https://github.com/dryvist/terraform-proxmox/commit/770b075f1c9c1d655fd5657e09f39fc68d8038b4))

## [1.63.0](https://github.com/dryvist/terraform-proxmox/compare/v1.62.0...v1.63.0) (2026-07-07)


### Features

* **firewall:** dual pipeline+siem zero-trust sources for the VLAN-40 rebuild ([#583](https://github.com/dryvist/terraform-proxmox/issues/583)) ([4ef5fe8](https://github.com/dryvist/terraform-proxmox/commit/4ef5fe8a0dccdf7321109a817063109527f05967))
* **firewall:** siem-scoped node_exporter scrape rule on the Proxmox hosts ([#585](https://github.com/dryvist/terraform-proxmox/issues/585)) ([2b7c9a4](https://github.com/dryvist/terraform-proxmox/commit/2b7c9a4d416bb417bbafefa7046b6d3d05485eb6))

## [1.62.0](https://github.com/dryvist/terraform-proxmox/compare/v1.61.1...v1.62.0) (2026-07-07)


### Features

* **constants:** ai_log_routing map — per-source index/sourcetype truth ([#584](https://github.com/dryvist/terraform-proxmox/issues/584)) ([1835b69](https://github.com/dryvist/terraform-proxmox/commit/1835b69b565081459b2abae05a60f5a93cb056b6)), closes [#579](https://github.com/dryvist/terraform-proxmox/issues/579)

## [1.61.1](https://github.com/dryvist/terraform-proxmox/compare/v1.61.0...v1.61.1) (2026-07-07)


### Bug Fixes

* **tests:** repair firewall module test suite and gate it in CI ([#582](https://github.com/dryvist/terraform-proxmox/issues/582)) ([576afe0](https://github.com/dryvist/terraform-proxmox/commit/576afe0725d8b092d7f85ee532fd81f81487a9c8)), closes [#580](https://github.com/dryvist/terraform-proxmox/issues/580)

## [1.61.0](https://github.com/dryvist/terraform-proxmox/compare/v1.60.0...v1.61.0) (2026-07-07)


### Features

* **telemetry:** per-source Cribl ports + universal logging firewall rules ([#578](https://github.com/dryvist/terraform-proxmox/issues/578)) ([af5d7a4](https://github.com/dryvist/terraform-proxmox/commit/af5d7a40ef753d6b1aeded00d6a4636599de6513))

## [1.60.0](https://github.com/dryvist/terraform-proxmox/compare/v1.59.0...v1.60.0) (2026-07-07)


### Features

* **ai:** add n8n + LangGraph to the AI orchestration tier ([#575](https://github.com/dryvist/terraform-proxmox/issues/575)) ([cc7582b](https://github.com/dryvist/terraform-proxmox/commit/cc7582b46f12f19ed698af52caa2f8a53b740f7d))

## [1.59.0](https://github.com/dryvist/terraform-proxmox/compare/v1.58.0...v1.59.0) (2026-07-06)


### Features

* **aws-infra:** gate pve public A record off by default (split-horizon DNS) ([#572](https://github.com/dryvist/terraform-proxmox/issues/572)) ([1112df1](https://github.com/dryvist/terraform-proxmox/commit/1112df1bf43a5f6f1029de4849941c5fdac8b559))

## [1.58.0](https://github.com/dryvist/terraform-proxmox/compare/v1.57.1...v1.58.0) (2026-07-06)


### Features

* **dr:** ingress VRRP HA + deployment.json S3 fetch failover ([#570](https://github.com/dryvist/terraform-proxmox/issues/570)) ([980d5cc](https://github.com/dryvist/terraform-proxmox/commit/980d5cc8186ca8ba72b16910162f7cccf8c01420))

## [1.57.1](https://github.com/dryvist/terraform-proxmox/compare/v1.57.0...v1.57.1) (2026-07-06)


### Bug Fixes

* **firewall:** allow DHCP on hermes-agent so it leases behind DROP ([#568](https://github.com/dryvist/terraform-proxmox/issues/568)) ([9db0404](https://github.com/dryvist/terraform-proxmox/commit/9db04041fd00f25e4ab8de527222d852501ec963))

## [1.57.0](https://github.com/dryvist/terraform-proxmox/compare/v1.56.1...v1.57.0) (2026-07-06)


### Features

* **firewall:** stage zero-trust rule scoping (disabled) ([0d58b03](https://github.com/dryvist/terraform-proxmox/commit/0d58b03f448974efac1bf80e36562dedf07caf26))

## [1.56.1](https://github.com/dryvist/terraform-proxmox/compare/v1.56.0...v1.56.1) (2026-07-05)


### Bug Fixes

* **aws-infra:** add missing Route53 A record for jevans-ms ([#559](https://github.com/dryvist/terraform-proxmox/issues/559)) ([7c8815a](https://github.com/dryvist/terraform-proxmox/commit/7c8815a82e6f34a46112e2e3a2454fbb08a1625c))

## [1.56.0](https://github.com/dryvist/terraform-proxmox/compare/v1.55.1...v1.56.0) (2026-07-05)


### Features

* **containers:** add agentgateway MCP/LLM/A2A data-plane proxy ([#562](https://github.com/dryvist/terraform-proxmox/issues/562)) ([2f3f617](https://github.com/dryvist/terraform-proxmox/commit/2f3f617f36bbcd5f396ff04e4992022a786f3ce2))

## [1.55.1](https://github.com/dryvist/terraform-proxmox/compare/v1.55.0...v1.55.1) (2026-07-05)


### Bug Fixes

* **ci:** mask *arr secrets and use heredoc GITHUB_ENV writes in drift workflow ([#557](https://github.com/dryvist/terraform-proxmox/issues/557)) ([7528d95](https://github.com/dryvist/terraform-proxmox/commit/7528d954507dac3a593dc8b9b7b6ac07d5020215))

## [1.55.0](https://github.com/dryvist/terraform-proxmox/compare/v1.54.0...v1.55.0) (2026-07-05)


### Features

* **aws-infra:** env-driven service-alias CNAMEs in the public zone ([#555](https://github.com/dryvist/terraform-proxmox/issues/555)) ([75e2c09](https://github.com/dryvist/terraform-proxmox/commit/75e2c09d2fe935babab34b743cac2aab43f8851c))

## [1.54.0](https://github.com/dryvist/terraform-proxmox/compare/v1.53.0...v1.54.0) (2026-07-05)


### Features

* **media:** add Sortarr insights dashboard to ingress + port constants ([#553](https://github.com/dryvist/terraform-proxmox/issues/553)) ([f2b07cc](https://github.com/dryvist/terraform-proxmox/commit/f2b07cc53a1d7768f147e33bdca9bee9a1cadaac))

## [1.53.0](https://github.com/dryvist/terraform-proxmox/compare/v1.52.1...v1.53.0) (2026-07-05)


### Features

* **ingress:** front Splunk HEC at splunk-hec.&lt;domain&gt; on the TLS entrypoint ([#550](https://github.com/dryvist/terraform-proxmox/issues/550)) ([7350f28](https://github.com/dryvist/terraform-proxmox/commit/7350f285d20e6d891c1b456dcc7dbd43a60f2ab6))

## [1.52.1](https://github.com/dryvist/terraform-proxmox/compare/v1.52.0...v1.52.1) (2026-07-05)


### Bug Fixes

* **vm:** ignore clone block changes to avoid ForceNew on re-import ([#548](https://github.com/dryvist/terraform-proxmox/issues/548)) ([394f96e](https://github.com/dryvist/terraform-proxmox/commit/394f96e9db3f9a9aa919a00230d1cd8c0de56c0c))

## [1.52.0](https://github.com/dryvist/terraform-proxmox/compare/v1.51.0...v1.52.0) (2026-07-04)


### Features

* enable issues:labeled trigger to close the auto-resolve loop ([#543](https://github.com/dryvist/terraform-proxmox/issues/543)) ([91aa2db](https://github.com/dryvist/terraform-proxmox/commit/91aa2db28b653bf6f9eeaa1581948a295f12efe6))

## [1.51.0](https://github.com/dryvist/terraform-proxmox/compare/v1.50.4...v1.51.0) (2026-07-04)


### Features

* **ingress:** LiteLLM router pool at llm.&lt;domain&gt;; chat route; drop dead entries ([#540](https://github.com/dryvist/terraform-proxmox/issues/540)) ([40ccd8c](https://github.com/dryvist/terraform-proxmox/commit/40ccd8c8754f6eda156223d5056f2c1dc5401e57))

## [1.50.4](https://github.com/dryvist/terraform-proxmox/compare/v1.50.3...v1.50.4) (2026-07-04)


### Bug Fixes

* **firewall:** outbound HTTPS for vectordb + rag containers ([#538](https://github.com/dryvist/terraform-proxmox/issues/538)) ([f127c4f](https://github.com/dryvist/terraform-proxmox/commit/f127c4f2a946e31b57caf3924abc460330df6a58))

## [1.50.3](https://github.com/dryvist/terraform-proxmox/compare/v1.50.2...v1.50.3) (2026-07-04)


### Bug Fixes

* **inventory:** allow non-apex pooled ingress in publish precondition ([#535](https://github.com/dryvist/terraform-proxmox/issues/535)) ([cdabb58](https://github.com/dryvist/terraform-proxmox/commit/cdabb58cf5d9f53b6f9c169cba3c2c346ec0c74a))

## [1.50.2](https://github.com/dryvist/terraform-proxmox/compare/v1.50.1...v1.50.2) (2026-07-04)


### Bug Fixes

* **firewall:** allow DHCP on vectordb + rag container options ([#533](https://github.com/dryvist/terraform-proxmox/issues/533)) ([4501af6](https://github.com/dryvist/terraform-proxmox/commit/4501af608fa39bfcd2c24c1d64e01253255d62e3))

## [1.50.1](https://github.com/dryvist/terraform-proxmox/compare/v1.50.0...v1.50.1) (2026-07-04)


### Bug Fixes

* **ingress:** match OpenBao backend pool keys to deployment container keys ([#531](https://github.com/dryvist/terraform-proxmox/issues/531)) ([5360f57](https://github.com/dryvist/terraform-proxmox/commit/5360f57a70507a3a450894b3fafa4125ca62f935))

## [1.50.0](https://github.com/dryvist/terraform-proxmox/compare/v1.49.0...v1.50.0) (2026-07-04)


### Features

* **ingress:** front IaC automation platform + RustFS S3 API by FQDN ([#523](https://github.com/dryvist/terraform-proxmox/issues/523)) ([2c5cb00](https://github.com/dryvist/terraform-proxmox/commit/2c5cb000a3fcc9c8bd7487b77fbf2ebaa3a90416))

## [1.49.0](https://github.com/dryvist/terraform-proxmox/compare/v1.48.0...v1.49.0) (2026-07-03)


### Features

* add LLM fabric foundation (VLAN end-state, llm-fast/router ports, firewall) ([#524](https://github.com/dryvist/terraform-proxmox/issues/524)) ([b94c5a3](https://github.com/dryvist/terraform-proxmox/commit/b94c5a31d0d4c014ef0d87481a9049cf208654c6))

## [1.48.0](https://github.com/dryvist/terraform-proxmox/compare/v1.47.2...v1.48.0) (2026-07-03)


### Features

* add AI PR care caller (dep review + release highlights) ([#519](https://github.com/dryvist/terraform-proxmox/issues/519)) ([003eedf](https://github.com/dryvist/terraform-proxmox/commit/003eedf5b235a33d243c2b7eb242feafee7c7466))

## [1.47.2](https://github.com/dryvist/terraform-proxmox/compare/v1.47.1...v1.47.2) (2026-07-02)


### Bug Fixes

* point callers at renamed cc- reusable workflows ([245a592](https://github.com/dryvist/terraform-proxmox/commit/245a59237b0f45f61783317eea0f7db17556b03f))

## [1.47.1](https://github.com/dryvist/terraform-proxmox/compare/v1.47.0...v1.47.1) (2026-07-02)


### Bug Fixes

* **firewall:** honeypot notify security-group name under 18-char cap ([e7d5aae](https://github.com/dryvist/terraform-proxmox/commit/e7d5aaef11a8be8ac5d9acc16b9e808a209df8c9))

## [1.47.0](https://github.com/dryvist/terraform-proxmox/compare/v1.46.3...v1.47.0) (2026-07-01)


### Features

* **honeypots:** network-wide deception fabric with instant phone alerting ([#491](https://github.com/dryvist/terraform-proxmox/issues/491)) ([39a8598](https://github.com/dryvist/terraform-proxmox/commit/39a8598475c0d1e3184dce6a0909075895563bb5))

## [1.46.3](https://github.com/dryvist/terraform-proxmox/compare/v1.46.2...v1.46.3) (2026-06-30)


### Bug Fixes

* **proxmox:** unblock the AI-orchestration tier apply (docker features + firewall group name) ([#508](https://github.com/dryvist/terraform-proxmox/issues/508)) ([f4788e2](https://github.com/dryvist/terraform-proxmox/commit/f4788e2bf892a34c0f8e6a66b58282e9125b77b3))

## [1.46.2](https://github.com/dryvist/terraform-proxmox/compare/v1.46.1...v1.46.2) (2026-06-29)


### Bug Fixes

* **containers:** ignore out-of-band idmap drift to protect media ([#505](https://github.com/dryvist/terraform-proxmox/issues/505)) ([692b23d](https://github.com/dryvist/terraform-proxmox/commit/692b23d20ec548cfc9e7b9e812ff5e65b7b19783))

## [1.46.1](https://github.com/dryvist/terraform-proxmox/compare/v1.46.0...v1.46.1) (2026-06-29)


### Bug Fixes

* **ci:** repair and enable the ci-fix wrapper ([#502](https://github.com/dryvist/terraform-proxmox/issues/502)) ([0ee7e0d](https://github.com/dryvist/terraform-proxmox/commit/0ee7e0dbf4b50d5ff58e76d74b85ef472aa049b5))

## [1.46.0](https://github.com/dryvist/terraform-proxmox/compare/v1.45.0...v1.46.0) (2026-06-27)


### Features

* **ai:** firewall + ports + ingress for AI orchestration stack ([#494](https://github.com/dryvist/terraform-proxmox/issues/494)) ([abbaa0c](https://github.com/dryvist/terraform-proxmox/commit/abbaa0c2606c3d3f246f3d163b15c19ad0aae2ab))

## [1.45.0](https://github.com/dryvist/terraform-proxmox/compare/v1.44.0...v1.45.0) (2026-06-27)


### Features

* **openbao:** on-prem static-key unseal + HA ingress + secret hierarchy ([#496](https://github.com/dryvist/terraform-proxmox/issues/496)) ([a740a84](https://github.com/dryvist/terraform-proxmox/commit/a740a8490c0d3737244ab4ed576d4d25d768c8e0))

## [1.44.0](https://github.com/dryvist/terraform-proxmox/compare/v1.43.1...v1.44.0) (2026-06-24)


### Features

* **inventory:** deployment.json desired-state from a private s3 store (fail-loud) ([#489](https://github.com/dryvist/terraform-proxmox/issues/489)) ([c239c12](https://github.com/dryvist/terraform-proxmox/commit/c239c12d8cef8bef796b7ac6bd1236a4329190b7))


### Bug Fixes

* **firewall:** allow DHCP on the object-storage container ([#490](https://github.com/dryvist/terraform-proxmox/issues/490)) ([dba2519](https://github.com/dryvist/terraform-proxmox/commit/dba25196fc0d1869685ae3e1a2ef4672b4b7bfd1))

## [1.43.1](https://github.com/dryvist/terraform-proxmox/compare/v1.43.0...v1.43.1) (2026-06-22)


### Bug Fixes

* use generic DOPPLER_TOKEN secret, drop vault-specific names ([#482](https://github.com/dryvist/terraform-proxmox/issues/482)) ([cd3a8d0](https://github.com/dryvist/terraform-proxmox/commit/cd3a8d0fd27280b2e36af6469cdc059dc121a1d3))

## [1.43.0](https://github.com/dryvist/terraform-proxmox/compare/v1.42.0...v1.43.0) (2026-06-22)


### Features

* **firewall:** add hermes-agent egress group for the autonomous agent LXC ([#484](https://github.com/dryvist/terraform-proxmox/issues/484)) ([e4485c0](https://github.com/dryvist/terraform-proxmox/commit/e4485c0894fc59a0c57eddb1fd74ebd3c6c5e1c2))

## [1.42.0](https://github.com/dryvist/terraform-proxmox/compare/v1.41.0...v1.42.0) (2026-06-22)


### Features

* **ingress:** front Splunk management API (8089) at splunk-mgmt ([#485](https://github.com/dryvist/terraform-proxmox/issues/485)) ([6ca9145](https://github.com/dryvist/terraform-proxmox/commit/6ca9145c90cd2600d5b1a590762b8fa999d892ff))

## [1.41.0](https://github.com/dryvist/terraform-proxmox/compare/v1.40.1...v1.41.0) (2026-06-21)


### Features

* **ci:** dispatch downstream revalidation on release ([#479](https://github.com/dryvist/terraform-proxmox/issues/479)) ([ee9322d](https://github.com/dryvist/terraform-proxmox/commit/ee9322d2f58e070a714e937ec6e31f45a8088927))

## [1.40.1](https://github.com/dryvist/terraform-proxmox/compare/v1.40.0...v1.40.1) (2026-06-20)


### Bug Fixes

* **docs:** rename netmon metric index to netmon_metrics ([#477](https://github.com/dryvist/terraform-proxmox/issues/477)) ([7ec6a15](https://github.com/dryvist/terraform-proxmox/commit/7ec6a153a44391efeee8c0f8f6e341bb9e57c0a6))

## [1.40.0](https://github.com/dryvist/terraform-proxmox/compare/v1.39.0...v1.40.0) (2026-06-19)


### Features

* **object-storage:** add RustFS LXC alongside MinIO for migration ([#472](https://github.com/dryvist/terraform-proxmox/issues/472)) ([d58116e](https://github.com/dryvist/terraform-proxmox/commit/d58116ef6ef4cc4e358ae38fc347e1f6d2fe998a))

## [1.39.0](https://github.com/dryvist/terraform-proxmox/compare/v1.38.2...v1.39.0) (2026-06-19)


### Features

* **servarr-config:** scheduled tofu-plan drift detection on self-hosted runner ([#471](https://github.com/dryvist/terraform-proxmox/issues/471)) ([50ab314](https://github.com/dryvist/terraform-proxmox/commit/50ab314065fd744ac10405a4cc021ff08ea9b2e8))

## [1.38.2](https://github.com/dryvist/terraform-proxmox/compare/v1.38.1...v1.38.2) (2026-06-17)


### Bug Fixes

* **firewall:** open TCP 9201 on cribl_stream containers for prometheus_rw ([#465](https://github.com/dryvist/terraform-proxmox/issues/465)) ([52bc357](https://github.com/dryvist/terraform-proxmox/commit/52bc3574ced96f99f5be0292656ecbf14dbe12b4))

## [1.38.1](https://github.com/dryvist/terraform-proxmox/compare/v1.38.0...v1.38.1) (2026-06-16)


### Bug Fixes

* **ingress:** drop the dead pi-hole route (no Pi-hole app on that backend) ([#463](https://github.com/dryvist/terraform-proxmox/issues/463)) ([e7e2cfc](https://github.com/dryvist/terraform-proxmox/commit/e7e2cfcd3a9a483d4d235513f1c516282a95c8e9))

## [1.38.0](https://github.com/dryvist/terraform-proxmox/compare/v1.37.0...v1.38.0) (2026-06-15)


### Features

* **storage:** document the appdata dataset for persistent app config ([9b3c1da](https://github.com/dryvist/terraform-proxmox/commit/9b3c1dace8d52318d1a3a359131bc22f7dfd6c01))

## [1.37.0](https://github.com/dryvist/terraform-proxmox/compare/v1.36.0...v1.37.0) (2026-06-15)


### Features

* **object-storage:** add RustFS object-storage LXC alongside MinIO for migration ([#456](https://github.com/dryvist/terraform-proxmox/issues/456)) ([1743a52](https://github.com/dryvist/terraform-proxmox/commit/1743a523f4a232bc33423de80cc0d4d363c38fcf))
* **proxmox-container:** derive Docker-in-LXC features from the docker tag ([#457](https://github.com/dryvist/terraform-proxmox/issues/457)) ([75db4a4](https://github.com/dryvist/terraform-proxmox/commit/75db4a472f68e3900fbb35aa05bb8eaf7bd2a3e6))

## [1.36.0](https://github.com/dryvist/terraform-proxmox/compare/v1.35.1...v1.36.0) (2026-06-14)


### Features

* **inventory:** gate the S3 publish on a precondition, fail before writing garbage ([3f0e2c9](https://github.com/dryvist/terraform-proxmox/commit/3f0e2c976184ff943758a48ce0706cb6241feb56))

## [1.35.1](https://github.com/dryvist/terraform-proxmox/compare/v1.35.0...v1.35.1) (2026-06-14)


### Bug Fixes

* **servarr-config:** align committed config to adopted live state ([#451](https://github.com/dryvist/terraform-proxmox/issues/451)) ([1497d55](https://github.com/dryvist/terraform-proxmox/commit/1497d5594537a7dc9a5481160784f978db316ce4))

## [1.35.0](https://github.com/dryvist/terraform-proxmox/compare/v1.34.1...v1.35.0) (2026-06-14)


### Features

* **servarr-config:** declarative Sonarr/Radarr config via devopsarr ([#448](https://github.com/dryvist/terraform-proxmox/issues/448)) ([d2352a7](https://github.com/dryvist/terraform-proxmox/commit/d2352a753b80da8fb8582b722ab59ff75ec1e84f))

## [1.34.1](https://github.com/dryvist/terraform-proxmox/compare/v1.34.0...v1.34.1) (2026-06-14)


### Bug Fixes

* **locals:** support static-IP exception hosts with positional VMIDs ([a6cceea](https://github.com/dryvist/terraform-proxmox/commit/a6cceeaa09c757ac037e0dd9f5438095e15e9004))

## [1.34.0](https://github.com/dryvist/terraform-proxmox/compare/v1.33.2...v1.34.0) (2026-06-14)


### Features

* **containers:** document unifi-metrics LXC for UniFi telemetry collector ([#440](https://github.com/dryvist/terraform-proxmox/issues/440)) ([ab33469](https://github.com/dryvist/terraform-proxmox/commit/ab334695e8c5146332ed71f2dace95bfbb473ce9))

## [1.33.2](https://github.com/dryvist/terraform-proxmox/compare/v1.33.1...v1.33.2) (2026-06-14)


### Bug Fixes

* **container:** ignore mount_point drift so applies don't replace media LXCs ([#439](https://github.com/dryvist/terraform-proxmox/issues/439)) ([f722f54](https://github.com/dryvist/terraform-proxmox/commit/f722f5434e4e62f7b9097de03fdd785684799a53))

## [1.33.1](https://github.com/dryvist/terraform-proxmox/compare/v1.33.0...v1.33.1) (2026-06-12)


### Bug Fixes

* **ci:** repoint shared reusable workflows to dryvist org ([#436](https://github.com/dryvist/terraform-proxmox/issues/436)) ([272eb26](https://github.com/dryvist/terraform-proxmox/commit/272eb264ef8462095e0e8f2225ec474021759388))

## [1.33.0](https://github.com/dryvist/terraform-proxmox/compare/v1.32.0...v1.33.0) (2026-06-12)


### Features

* **containers:** deterministic MAC + reserved-IP contract for DHCP-first guests ([#430](https://github.com/dryvist/terraform-proxmox/issues/430)) ([9103512](https://github.com/dryvist/terraform-proxmox/commit/91035129dab73e2a01eddfce25a19c694118db8f))
* **firewall:** cribl_s2s port 10300 for remote Edge -&gt; HAProxy -&gt; Stream ([#424](https://github.com/dryvist/terraform-proxmox/issues/424)) ([93bb34f](https://github.com/dryvist/terraform-proxmox/commit/93bb34f3d5962739ee1a06cb90b47e7e5247be63))
* **storage:** document the databases dataset shape in deployment.json.example ([#426](https://github.com/dryvist/terraform-proxmox/issues/426)) ([10472ce](https://github.com/dryvist/terraform-proxmox/commit/10472cec6ae10b4ebe828ab62c401966089efd88))


### Bug Fixes

* **splunk:** deploy natively — drop dead :10.0.2 compose, pre-own /opt/splunk as 41812 ([#425](https://github.com/dryvist/terraform-proxmox/issues/425)) ([4fd485d](https://github.com/dryvist/terraform-proxmox/commit/4fd485d871dc4283c86836ed07420e3a58e261bb))
* **sync:** env-driven sync destination; detect untracked changes; PR-based commit flow ([#428](https://github.com/dryvist/terraform-proxmox/issues/428)) ([f7bcae1](https://github.com/dryvist/terraform-proxmox/commit/f7bcae140054149aa0e94426c3b001100b3a06e6))
* **terragrunt:** wait on held state locks instead of failing (-lock-timeout=10m) ([#431](https://github.com/dryvist/terraform-proxmox/issues/431)) ([3e819ee](https://github.com/dryvist/terraform-proxmox/commit/3e819eef7f214d764f64f543bd5d8a68463f6f33))
* **vm:** ignore cloud-init dns drift to avoid rebuilding the non-removable ide2 drive ([#432](https://github.com/dryvist/terraform-proxmox/issues/432)) ([e888eb7](https://github.com/dryvist/terraform-proxmox/commit/e888eb7b5127ac98c435af710f70fd6c01a0c7df))

## [1.32.0](https://github.com/dryvist/terraform-proxmox/compare/v1.31.0...v1.32.0) (2026-06-11)


### Features

* **vm:** explicit guest DNS servers derived from the DNS containers ([#419](https://github.com/dryvist/terraform-proxmox/issues/419)) ([2979bee](https://github.com/dryvist/terraform-proxmox/commit/2979beef2e3c9be4058c94f00a3e864d52d16521))

## [1.31.0](https://github.com/dryvist/terraform-proxmox/compare/v1.30.2...v1.31.0) (2026-06-11)


### Features

* **pipeline:** single-source syslog port map + standard-frontend firewall + Cribl telemetry egress ([#416](https://github.com/dryvist/terraform-proxmox/issues/416)) ([f9ed855](https://github.com/dryvist/terraform-proxmox/commit/f9ed855eb636107764f09945696d27c8f5ec4f95))

## [1.30.2](https://github.com/dryvist/terraform-proxmox/compare/v1.30.1...v1.30.2) (2026-06-10)


### Bug Fixes

* **ci:** grant actions:read to retrigger-pr-checks caller ([#414](https://github.com/dryvist/terraform-proxmox/issues/414)) ([5e9658d](https://github.com/dryvist/terraform-proxmox/commit/5e9658dbe58a8f2e07bb4985cd5c0901b464e365))

## [1.30.1](https://github.com/dryvist/terraform-proxmox/compare/v1.30.0...v1.30.1) (2026-06-10)


### Bug Fixes

* **firewall:** allow inbound HEC on cribl_edge for netmon probers ([#411](https://github.com/dryvist/terraform-proxmox/issues/411)) ([9f1bf31](https://github.com/dryvist/terraform-proxmox/commit/9f1bf31a7a89761c38c7594f915358378cc6593e))

## [1.30.0](https://github.com/dryvist/terraform-proxmox/compare/v1.29.0...v1.30.0) (2026-06-10)


### Features

* **monitoring:** adopt 6-digit VMID + DHCP/DNS-first addressing ([#409](https://github.com/dryvist/terraform-proxmox/issues/409)) ([c36ef1e](https://github.com/dryvist/terraform-proxmox/commit/c36ef1e52a2f65f72208efac4990779836c42c1c))

## [1.29.0](https://github.com/dryvist/terraform-proxmox/compare/v1.28.0...v1.29.0) (2026-06-09)


### Features

* **inventory:** publish ansible_inventory to S3 (native aws_s3_object) ([#404](https://github.com/dryvist/terraform-proxmox/issues/404)) ([cef048c](https://github.com/dryvist/terraform-proxmox/commit/cef048cc3b1e84a1f2cf7918cf8f21bfb0da3d58))

## [1.28.0](https://github.com/dryvist/terraform-proxmox/compare/v1.27.0...v1.28.0) (2026-06-09)


### Features

* **monitoring:** harden network-quality stack to Prometheus-native ([#403](https://github.com/dryvist/terraform-proxmox/issues/403)) ([a98962f](https://github.com/dryvist/terraform-proxmox/commit/a98962fa6b4f4501f2aff6d0e76dfb083cdd04ab))

## [1.27.0](https://github.com/dryvist/terraform-proxmox/compare/v1.26.0...v1.27.0) (2026-06-09)


### Features

* **monitoring:** add per-WAN network-diagnosis probers and netmon Splunk index ([#401](https://github.com/dryvist/terraform-proxmox/issues/401)) ([6160211](https://github.com/dryvist/terraform-proxmox/commit/6160211ede91ae04778caea6e72ccf5d74b10289))

## [1.26.0](https://github.com/dryvist/terraform-proxmox/compare/v1.25.1...v1.26.0) (2026-06-09)


### Features

* **ingress:** add Proxmox cluster UI apex route (subdomain apex) ([#400](https://github.com/dryvist/terraform-proxmox/issues/400)) ([147be78](https://github.com/dryvist/terraform-proxmox/commit/147be78016f36d6dba5ded079edf45e8dbaddedd))

## [1.25.1](https://github.com/dryvist/terraform-proxmox/compare/v1.25.0...v1.25.1) (2026-06-07)


### Bug Fixes

* **monitoring:** correct SmokePing vm_id from placeholder 150 to 196 ([#396](https://github.com/dryvist/terraform-proxmox/issues/396)) ([8b52848](https://github.com/dryvist/terraform-proxmox/commit/8b528488215bbb9f3008c615a2e0dc176cd0e41d))

## [1.25.0](https://github.com/dryvist/terraform-proxmox/compare/v1.24.2...v1.25.0) (2026-06-07)


### Features

* **monitoring:** add SmokePing + speedtest network-quality LXC ([#394](https://github.com/dryvist/terraform-proxmox/issues/394)) ([713c35a](https://github.com/dryvist/terraform-proxmox/commit/713c35abf57e4742299314a0f9aa0c7c6ebe5ae7))

## [1.24.2](https://github.com/dryvist/terraform-proxmox/compare/v1.24.1...v1.24.2) (2026-06-07)


### Bug Fixes

* **storage:** replace deprecated proxmox_virtual_environment_datastores with proxmox_datastores ([#392](https://github.com/dryvist/terraform-proxmox/issues/392)) ([9aee7bf](https://github.com/dryvist/terraform-proxmox/commit/9aee7bf655b89c099df5d2be613f3e5daf45132d))

## [1.24.1](https://github.com/dryvist/terraform-proxmox/compare/v1.24.0...v1.24.1) (2026-06-06)


### Bug Fixes

* **splunk-vm:** ignore disk drift to unblock apply on live bootdisk ([#390](https://github.com/dryvist/terraform-proxmox/issues/390)) ([a2a5cf3](https://github.com/dryvist/terraform-proxmox/commit/a2a5cf3752eb20debabad76130fad46d1c63664b))

## [1.24.0](https://github.com/dryvist/terraform-proxmox/compare/v1.23.0...v1.24.0) (2026-06-05)


### Features

* **ingress:** expose Ollama API via Traefik ([#387](https://github.com/dryvist/terraform-proxmox/issues/387)) ([f489003](https://github.com/dryvist/terraform-proxmox/commit/f489003e2767a348f7b8bdd9668ab5d15282e5a9))

## [1.23.0](https://github.com/dryvist/terraform-proxmox/compare/v1.22.3...v1.23.0) (2026-06-05)


### Features

* **secrets:** scaffold OpenBao secrets manager IaC (Raft node 1) ([2d27e0e](https://github.com/dryvist/terraform-proxmox/commit/2d27e0ee5eddc73da53f22ee0c870642844e6701))

## [1.22.3](https://github.com/dryvist/terraform-proxmox/compare/v1.22.2...v1.22.3) (2026-06-04)


### Bug Fixes

* **security:** constrain PBS ISO Renovate version regex ([#383](https://github.com/dryvist/terraform-proxmox/issues/383)) ([39aa2e0](https://github.com/dryvist/terraform-proxmox/commit/39aa2e0f2c1e5f946bc37b42594080d9cffafe84))

## [1.22.2](https://github.com/dryvist/terraform-proxmox/compare/v1.22.1...v1.22.2) (2026-06-04)


### Bug Fixes

* **storage:** bump PBS ISO to 4.2-1, track via Renovate ([#381](https://github.com/dryvist/terraform-proxmox/issues/381)) ([e0c17bc](https://github.com/dryvist/terraform-proxmox/commit/e0c17bc4c5a73383f9b0d90f95dede4a7add17f5))

## [1.22.1](https://github.com/dryvist/terraform-proxmox/compare/v1.22.0...v1.22.1) (2026-06-04)


### Bug Fixes

* **dev:** point nix-devenv flake ref at dryvist owner ([#379](https://github.com/dryvist/terraform-proxmox/issues/379)) ([f8a17b3](https://github.com/dryvist/terraform-proxmox/commit/f8a17b30fba87b1bb9cd39400d7f3cf30bc1b5f8))

## [1.22.0](https://github.com/dryvist/terraform-proxmox/compare/v1.21.0...v1.22.0) (2026-06-04)


### Features

* **backup:** PBS appliance VM (ISO) declaration + ISO var ([#377](https://github.com/dryvist/terraform-proxmox/issues/377)) ([b1f753e](https://github.com/dryvist/terraform-proxmox/commit/b1f753e951b1d2031ab9fb4080264258264b33f5))

## [1.21.0](https://github.com/dryvist/terraform-proxmox/compare/v1.20.0...v1.21.0) (2026-06-04)


### Features

* **storage:** per-dataset ZFS properties in node_storage ([#374](https://github.com/dryvist/terraform-proxmox/issues/374)) ([1bd422b](https://github.com/dryvist/terraform-proxmox/commit/1bd422b98f884335ee34a8b945db91fa004e7a84))

## [1.20.0](https://github.com/dryvist/terraform-proxmox/compare/v1.19.0...v1.20.0) (2026-06-04)


### Features

* **splunk:** mark splunk ingress as https backend ([#372](https://github.com/dryvist/terraform-proxmox/issues/372)) ([0e4926f](https://github.com/dryvist/terraform-proxmox/commit/0e4926f93dbe11d59bc69ecebea319fc1a5bc978))

## [1.19.0](https://github.com/dryvist/terraform-proxmox/compare/v1.18.1...v1.19.0) (2026-06-04)


### Features

* **splunk:** tag splunk NIC onto siem VLAN + front via Traefik ([#369](https://github.com/dryvist/terraform-proxmox/issues/369)) ([6c98875](https://github.com/dryvist/terraform-proxmox/commit/6c9887567900b5fcfa6c3dbaa6ec4895baba489b))

## [1.18.1](https://github.com/dryvist/terraform-proxmox/compare/v1.18.0...v1.18.1) (2026-06-04)


### Bug Fixes

* **vm:** ignore cloud-init ip_config drift to avoid rebuilding the non-removable cloud-init drive ([#366](https://github.com/dryvist/terraform-proxmox/issues/366)) ([920f2a8](https://github.com/dryvist/terraform-proxmox/commit/920f2a8c63a1f18214b0e0bc20eca808c438d281))

## [1.18.0](https://github.com/dryvist/terraform-proxmox/compare/v1.17.0...v1.18.0) (2026-06-04)


### Features

* **ingress:** expose Open WebUI (llm) via Traefik + add LLM service ports ([#362](https://github.com/dryvist/terraform-proxmox/issues/362)) ([2607ca3](https://github.com/dryvist/terraform-proxmox/commit/2607ca340bddbde4c358796f897c17bf04c553ca))

## [1.17.0](https://github.com/dryvist/terraform-proxmox/compare/v1.16.0...v1.17.0) (2026-06-03)


### Features

* **network:** untagged-native NIC support + static IP override ([fa50592](https://github.com/dryvist/terraform-proxmox/commit/fa5059252a133b2f798bc986a0528d8954fac36c))

## [1.16.0](https://github.com/dryvist/terraform-proxmox/compare/v1.15.0...v1.16.0) (2026-06-03)


### Features

* **network:** rename lan_mgmt→mgmt; place Traefik ingress on mgmt VLAN ([#358](https://github.com/dryvist/terraform-proxmox/issues/358)) ([428d3da](https://github.com/dryvist/terraform-proxmox/commit/428d3da174a147cea7ae95e20e230a2ac74ca736))

## [1.15.0](https://github.com/dryvist/terraform-proxmox/compare/v1.14.0...v1.15.0) (2026-06-03)


### Features

* **inventory:** validate ansible_inventory against the schema before sync ([#356](https://github.com/dryvist/terraform-proxmox/issues/356)) ([402c5c9](https://github.com/dryvist/terraform-proxmox/commit/402c5c903f4841a980bc52161e423c9cbc45e027))

## [1.14.0](https://github.com/dryvist/terraform-proxmox/compare/v1.13.0...v1.14.0) (2026-06-03)


### Features

* **ingress:** single inventory-derived ingress route table (DRY) ([#352](https://github.com/dryvist/terraform-proxmox/issues/352)) ([c4bd8f8](https://github.com/dryvist/terraform-proxmox/commit/c4bd8f83d1316aff20caf712e2f14a418b4e4e74))
* **media:** declare Traefik TLS ingress LXC (215) on media VLAN ([#351](https://github.com/dryvist/terraform-proxmox/issues/351)) ([c2b9913](https://github.com/dryvist/terraform-proxmox/commit/c2b9913c0bab63914d91435f7121e3c347fabd17))


### Bug Fixes

* **terragrunt:** resolve inventory sync to public worktree layout ([#349](https://github.com/dryvist/terraform-proxmox/issues/349)) ([a84ae73](https://github.com/dryvist/terraform-proxmox/commit/a84ae73955db914db4d9f5bd5816536b5baa2abf))

## [1.13.0](https://github.com/dryvist/terraform-proxmox/compare/v1.12.0...v1.13.0) (2026-06-02)


### Features

* **ci:** multi-layer secret scanning (gitleaks + private denylist) ([#339](https://github.com/dryvist/terraform-proxmox/issues/339)) ([1cb3e35](https://github.com/dryvist/terraform-proxmox/commit/1cb3e351f4c6b460d82d0eb3e3b66dca23c56b78))
* **sops:** add plex_claim_token to terraform.sops.json ([#347](https://github.com/dryvist/terraform-proxmox/issues/347)) ([63a901f](https://github.com/dryvist/terraform-proxmox/commit/63a901feae00a543b33249f9f704c663b2be2a29))

## [1.12.0](https://github.com/dryvist/terraform-proxmox/compare/v1.11.0...v1.12.0) (2026-06-01)


### Features

* **idrac:** manage idrac-kvm (251) as Docker-in-LXC on ports 5410/5710 ([#324](https://github.com/dryvist/terraform-proxmox/issues/324)) ([7d9d19e](https://github.com/dryvist/terraform-proxmox/commit/7d9d19ec3e3fad43a9b6ca94fa6911340cc7c133))
* **media:** add Jellyseerr request UI (LXC 214) on media_svc ([#336](https://github.com/dryvist/terraform-proxmox/issues/336)) ([3bd4d5f](https://github.com/dryvist/terraform-proxmox/commit/3bd4d5f2333d1391e12343c8edd785d1b17bebe9))
* **media:** redirect stack to proxmox-1 + declare rpool node_storage ([e39a02c](https://github.com/dryvist/terraform-proxmox/commit/e39a02c712302108632c1c696cd83ce4f854f163))
* **media:** VPN-locked media stack LXCs on proxmox-2 (download-vpn/sonarr/radarr/plex) ([#327](https://github.com/dryvist/terraform-proxmox/issues/327)) ([4673dc8](https://github.com/dryvist/terraform-proxmox/commit/4673dc8f34cd94f818ae5445a1824e43ee8c5340))
* **multi-node:** node placement, proxmox-2/proxmox-3 storage, safety gates ([#325](https://github.com/dryvist/terraform-proxmox/issues/325)) ([6b3277f](https://github.com/dryvist/terraform-proxmox/commit/6b3277f4e8764f27f0cdc3bb1f62e1a0c1cb3c4b))
* **network:** per-VLAN CIDR model replacing flat network_prefix ([#331](https://github.com/dryvist/terraform-proxmox/issues/331)) ([72b292d](https://github.com/dryvist/terraform-proxmox/commit/72b292d1b11181ef3b2c68c77b9e935d4b7ff99a))


### Bug Fixes

* **ci:** repoint release-please caller to org-native reusable workflow ([#342](https://github.com/dryvist/terraform-proxmox/issues/342)) ([31b8e07](https://github.com/dryvist/terraform-proxmox/commit/31b8e07dddecee33ce123b32d3437bbfe929b1b3))
* **ci:** retarget reusable-workflow uses: refs to current org homes ([#326](https://github.com/dryvist/terraform-proxmox/issues/326)) ([c7b2def](https://github.com/dryvist/terraform-proxmox/commit/c7b2def173e2d7ce16db4cf1d2a70e547d573f21))
* **media:** align node_name with live PVE member name proxmox-1 ([6420bdd](https://github.com/dryvist/terraform-proxmox/commit/6420bdd0839d5a187ef89cb90794201682be5ca5))

## [1.11.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.10.1...v1.11.0) (2026-05-25)


### Features

* **acme:** SAN list + per-LXC/VM cert delivery via null_resource ([#320](https://github.com/JacobPEvans/terraform-proxmox/issues/320)) ([591071a](https://github.com/JacobPEvans/terraform-proxmox/commit/591071a6fa2a7e841610b8107a1dd0d6e3dfe698))

## [1.10.1](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.10.0...v1.10.1) (2026-05-25)


### Bug Fixes

* **deployment:** drop keyctl/fuse from infisical+openproject features ([#318](https://github.com/JacobPEvans/terraform-proxmox/issues/318)) ([fdc4d36](https://github.com/JacobPEvans/terraform-proxmox/commit/fdc4d3613a2a73a6498e7fac0545eff4afbc7c94))

## [1.10.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.9.1...v1.10.0) (2026-05-24)


### Features

* provision Infisical LXC at vm_id 108 with firewall + DRY constants ([#315](https://github.com/JacobPEvans/terraform-proxmox/issues/315)) ([17ef7ea](https://github.com/JacobPEvans/terraform-proxmox/commit/17ef7ea761ed42766d9fba2d3e1071c025e9aee5))

## [1.9.1](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.9.0...v1.9.1) (2026-05-24)


### Bug Fixes

* initialize OpenTofu in Copilot setup workflow ([#301](https://github.com/JacobPEvans/terraform-proxmox/issues/301)) ([84fa2f1](https://github.com/JacobPEvans/terraform-proxmox/commit/84fa2f10d90f0ca41368271dea7102b58bccc228))

## [1.9.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.8.0...v1.9.0) (2026-05-20)


### Features

* **poweredge:** declarative inventory module for cluster join ([#296](https://github.com/JacobPEvans/terraform-proxmox/issues/296)) ([40fabb3](https://github.com/JacobPEvans/terraform-proxmox/commit/40fabb3b594a2bc6428ef38119b0e445bfed150e))

## [1.8.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.7.0...v1.8.0) (2026-05-16)


### Features

* **firewall:** add idrac-kvm VM 251 with tag-driven internal firewall ([#294](https://github.com/JacobPEvans/terraform-proxmox/issues/294)) ([a67c2fa](https://github.com/JacobPEvans/terraform-proxmox/commit/a67c2fab125a2074d371797678c6c88205d97264))
* **firewall:** allow UDP/123 from VM subnets to Proxmox hosts ([#290](https://github.com/JacobPEvans/terraform-proxmox/issues/290)) ([c55ed2f](https://github.com/JacobPEvans/terraform-proxmox/commit/c55ed2f2f5814b8c06ef3b6602a4b3fb9d6db535)), closes [#285](https://github.com/JacobPEvans/terraform-proxmox/issues/285)

## [1.7.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.6.5...v1.7.0) (2026-05-14)


### Features

* **containers:** add OpenProject Community Edition LXC ([#284](https://github.com/JacobPEvans/terraform-proxmox/issues/284)) ([4d7cead](https://github.com/JacobPEvans/terraform-proxmox/commit/4d7ceadfdd7e49704eaedb9868516f23dbac77b1))

## [1.6.5](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.6.4...v1.6.5) (2026-05-07)


### Bug Fixes

* **acme:** complete proxmox_acme_* rename with state migration ([#270](https://github.com/JacobPEvans/terraform-proxmox/issues/270)) ([5afe3f1](https://github.com/JacobPEvans/terraform-proxmox/commit/5afe3f1aeb614603914fa005a65c544bfcc38b50))
* **tests:** add missing validation tests for 17 variable blocks ([#272](https://github.com/JacobPEvans/terraform-proxmox/issues/272)) ([1e999ed](https://github.com/JacobPEvans/terraform-proxmox/commit/1e999ed218d1eef9c1f5af6483a40e51800c275e))

## [1.6.4](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.6.3...v1.6.4) (2026-05-06)


### Bug Fixes

* re-enable checkov security scanning, bump rev to 3.2.526 ([#126](https://github.com/JacobPEvans/terraform-proxmox/issues/126)) [issue-solver-2026-05-06] ([736909e](https://github.com/JacobPEvans/terraform-proxmox/commit/736909e171da3fe884643b51787a306b6c0023af))

## [1.6.3](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.6.2...v1.6.3) (2026-05-06)


### Bug Fixes

* **ci:** remove deprecated app-id secret passthrough ([a9b2cbd](https://github.com/JacobPEvans/terraform-proxmox/commit/a9b2cbd78b27d200b7b57916e828e1ca7057cd9a))

## [1.6.2](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.6.1...v1.6.2) (2026-04-21)


### Bug Fixes

* add bot PR CI retrigger workflow ([#261](https://github.com/JacobPEvans/terraform-proxmox/issues/261)) ([91a8814](https://github.com/JacobPEvans/terraform-proxmox/commit/91a88141e1932cb42499a59c60513e800433e0f4))

## [1.6.1](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.6.0...v1.6.1) (2026-04-18)


### Bug Fixes

* assume credentials in environment for pre-push hooks ([#258](https://github.com/JacobPEvans/terraform-proxmox/issues/258)) ([fd1eca1](https://github.com/JacobPEvans/terraform-proxmox/commit/fd1eca10447c6e031d0d48d528b70e281d69b641))

## [1.6.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.5.3...v1.6.0) (2026-04-18)


### Features

* declare Samba NAS inventory contract ([#254](https://github.com/JacobPEvans/terraform-proxmox/issues/254)) ([6ac67b3](https://github.com/JacobPEvans/terraform-proxmox/commit/6ac67b3ba5b047f050b96a7e2b6c0e1455e95b44))

## [1.5.3](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.5.2...v1.5.3) (2026-04-13)


### Bug Fixes

* recompile gh-aw workflows with v0.68.1 ([d858ec3](https://github.com/JacobPEvans/terraform-proxmox/commit/d858ec311d9659acfd6df7494b643354ad281edb))

## [1.5.2](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.5.1...v1.5.2) (2026-04-12)


### Bug Fixes

* correct Cribl Stream API port to 9000 ([#228](https://github.com/JacobPEvans/terraform-proxmox/issues/228)) ([a42f6bb](https://github.com/JacobPEvans/terraform-proxmox/commit/a42f6bbf823a7b082ab9daf6efec2adc60b04bc1))

## [1.5.1](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.5.0...v1.5.1) (2026-04-12)


### Bug Fixes

* correct Cribl Edge API port to 9420 and support assumed-role credentials in hooks ([#223](https://github.com/JacobPEvans/terraform-proxmox/issues/223)) ([9e2ff12](https://github.com/JacobPEvans/terraform-proxmox/commit/9e2ff12c2745d2f4c6ec6804171dd219c402026f))

## [1.5.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.4.0...v1.5.0) (2026-04-08)


### Features

* add AI merge gate ([#215](https://github.com/JacobPEvans/terraform-proxmox/issues/215)) ([c45e616](https://github.com/JacobPEvans/terraform-proxmox/commit/c45e61639230a0c315e59cdf1975d4f8ca73b160))

## [1.4.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.3.2...v1.4.0) (2026-04-07)


### Features

* add MinIO LXC container for artifact storage ([#216](https://github.com/JacobPEvans/terraform-proxmox/issues/216)) ([2b16d08](https://github.com/JacobPEvans/terraform-proxmox/commit/2b16d0849b1314aae096d1a2a0da56a77b15557d))

## [1.3.2](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.3.1...v1.3.2) (2026-04-04)


### Bug Fixes

* remove claude-review workflow — replaced by Gemini + Copilot ([#212](https://github.com/JacobPEvans/terraform-proxmox/issues/212)) ([928b6f6](https://github.com/JacobPEvans/terraform-proxmox/commit/928b6f6c90426b108074cf23a5c24c22d72902ce))

## [1.3.1](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.3.0...v1.3.1) (2026-04-02)


### Bug Fixes

* use nix-devenv terraform shell instead of local flake.nix ([#210](https://github.com/JacobPEvans/terraform-proxmox/issues/210)) ([e1b7a61](https://github.com/JacobPEvans/terraform-proxmox/commit/e1b7a61a82cb7419cdd3983629381a5f611fa44f))

## [1.3.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.2.1...v1.3.0) (2026-03-25)


### Features

* auto-sync inventory to downstream repos after apply ([#207](https://github.com/JacobPEvans/terraform-proxmox/issues/207)) ([2fc6fb4](https://github.com/JacobPEvans/terraform-proxmox/commit/2fc6fb47d3b5c65fece2c280f675464dec73680e))

## [1.2.1](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.2.0...v1.2.1) (2026-03-25)


### Bug Fixes

* sync terragrunt provider version with main.tf ([#206](https://github.com/JacobPEvans/terraform-proxmox/issues/206)) ([e9a6ef7](https://github.com/JacobPEvans/terraform-proxmox/commit/e9a6ef7e9d7d613211d773925c00250faad47559))

## [1.2.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.1.0...v1.2.0) (2026-03-22)


### Features

* add FQDN auto-config and pipeline container definitions ([#185](https://github.com/JacobPEvans/terraform-proxmox/issues/185)) ([7f2a6e4](https://github.com/JacobPEvans/terraform-proxmox/commit/7f2a6e42b19783cb64e5d5ab1657f684b3e7b034))
* add host-level NAS storage config for ansible-proxmox consumption ([#184](https://github.com/JacobPEvans/terraform-proxmox/issues/184)) ([71fa736](https://github.com/JacobPEvans/terraform-proxmox/commit/71fa736e9d76baf1719c12313b86e9810f2a7bde))
* add LlamaIndex container and fix Qdrant swap ([#194](https://github.com/JacobPEvans/terraform-proxmox/issues/194)) ([54f42d3](https://github.com/JacobPEvans/terraform-proxmox/commit/54f42d3d328170b3dad47632f0c73c0dada97171))
* complete deployment.json migration, delete terraform.tfvars ([#186](https://github.com/JacobPEvans/terraform-proxmox/issues/186)) ([30cef3c](https://github.com/JacobPEvans/terraform-proxmox/commit/30cef3c95ae01dd7dbced434dc6021f11c6e3116))


### Bug Fixes

* add .file-size.yml with extended limit for TROUBLESHOOTING ([#199](https://github.com/JacobPEvans/terraform-proxmox/issues/199)) ([5da46ee](https://github.com/JacobPEvans/terraform-proxmox/commit/5da46ee867f301244e20140bf5dfee1fdf62f1ae))
* add release-please config for manifest mode ([f17447f](https://github.com/JacobPEvans/terraform-proxmox/commit/f17447f8f0550451b6571cc352fcf7238232f0dd))
* add syslog and netflow firewall rules to Cribl Stream containers ([#189](https://github.com/JacobPEvans/terraform-proxmox/issues/189)) ([51737aa](https://github.com/JacobPEvans/terraform-proxmox/commit/51737aa0b845d321a3a0af3c2073a2328f98071d))
* **ci:** add pull-requests:write for release-please auto-approve ([8dfe391](https://github.com/JacobPEvans/terraform-proxmox/commit/8dfe391755961c81aa0ed6a2363a4bdf188df6bb))
* **ci:** implement Merge Gatekeeper pattern with ci-gate.yml ([#187](https://github.com/JacobPEvans/terraform-proxmox/issues/187)) ([dc3126f](https://github.com/JacobPEvans/terraform-proxmox/commit/dc3126fca6e86f7698b489d3080d18eb942cf4eb))
* split oversized files and resolve lint errors blocking CI ([#203](https://github.com/JacobPEvans/terraform-proxmox/issues/203)) ([36b77df](https://github.com/JacobPEvans/terraform-proxmox/commit/36b77df4fae09fecd65889ddfaf68b01f53acff0))
* sync release-please config, permissions, VERSION, and unpin workflow ([c8f7b1a](https://github.com/JacobPEvans/terraform-proxmox/commit/c8f7b1a0a7548ebfaf0498adc2428602279fe27a))

## [1.1.0](https://github.com/JacobPEvans/terraform-proxmox/compare/v1.0.0...v1.1.0) (2026-03-11)


### Features

* add ansible_inventory output for dynamic Ansible integration ([#85](https://github.com/JacobPEvans/terraform-proxmox/issues/85)) ([8835db4](https://github.com/JacobPEvans/terraform-proxmox/commit/8835db429834cec83894eac55655720111744dca))
* add apt-cacher-ng LXC container (VMID 106) ([#179](https://github.com/JacobPEvans/terraform-proxmox/issues/179)) ([ad3efcb](https://github.com/JacobPEvans/terraform-proxmox/commit/ad3efcba1b574fea9cf31969cc46b88620a98d53))
* add CI auto-fix workflow and replace Claude Code placeholder ([#104](https://github.com/JacobPEvans/terraform-proxmox/issues/104)) ([79c2b93](https://github.com/JacobPEvans/terraform-proxmox/commit/79c2b9386c4079e7a8d683ad6b605eeaf9fe3365))
* add daily repo health audit agentic workflow ([#181](https://github.com/JacobPEvans/terraform-proxmox/issues/181)) ([4a16c51](https://github.com/JacobPEvans/terraform-proxmox/commit/4a16c5126e721cc09a4c0ec9384eddd844e71d35))
* add dynamic startup order to VM and container modules ([#78](https://github.com/JacobPEvans/terraform-proxmox/issues/78)) ([4adf4fb](https://github.com/JacobPEvans/terraform-proxmox/commit/4adf4fb834fa9ad7c458a4f70f3183ca20a834cb))
* add final PR review workflow ([#107](https://github.com/JacobPEvans/terraform-proxmox/issues/107)) ([e0cdb86](https://github.com/JacobPEvans/terraform-proxmox/commit/e0cdb8618275c6315f8a8acf09c01618c152088b))
* add HAProxy container, Cribl storage, and fix Splunk disk layout ([#82](https://github.com/JacobPEvans/terraform-proxmox/issues/82)) ([35abfb9](https://github.com/JacobPEvans/terraform-proxmox/commit/35abfb9164bbb44454854df9e20bb42e2ae1e832))
* add mailpit and ntfy LXC containers for notification services ([#132](https://github.com/JacobPEvans/terraform-proxmox/issues/132)) ([0545d8b](https://github.com/JacobPEvans/terraform-proxmox/commit/0545d8bb1ba52e9c0e2eb1a615f49c6ec116507a))
* add native SOPS/age integration via sops_decrypt_file() ([#113](https://github.com/JacobPEvans/terraform-proxmox/issues/113)) ([faf7bb2](https://github.com/JacobPEvans/terraform-proxmox/commit/faf7bb2f7da3377bff01dce23b9e6b9084169fa5))
* add netflow_ports to pipeline_constants and update docs ([#111](https://github.com/JacobPEvans/terraform-proxmox/issues/111)) ([267c4c1](https://github.com/JacobPEvans/terraform-proxmox/commit/267c4c12432f5ae895e40eb7dc581879cb4f4b49))
* add per-repo devShell with Terraform/Terragrunt tools ([#154](https://github.com/JacobPEvans/terraform-proxmox/issues/154)) ([3b05327](https://github.com/JacobPEvans/terraform-proxmox/commit/3b053271ae614d9d4c38187846a4eacd375b78bd))
* add Pi-Hole DNS container to infrastructure tier (ID 104) ([#80](https://github.com/JacobPEvans/terraform-proxmox/issues/80)) ([e735315](https://github.com/JacobPEvans/terraform-proxmox/commit/e7353153ae7b157c699a64678fa3aebb87555414))
* add Qdrant vector database container with firewall rules ([#177](https://github.com/JacobPEvans/terraform-proxmox/issues/177)) ([7a23464](https://github.com/JacobPEvans/terraform-proxmox/commit/7a23464c8610e7c0669ea8d3e987e57c9774be80))
* add SOPS/age secrets management integration ([e7518b7](https://github.com/JacobPEvans/terraform-proxmox/commit/e7518b7e244007ac3f813afebb0a4e7849c18581))
* adopt conventional branch standard (feature/, bugfix/) ([#168](https://github.com/JacobPEvans/terraform-proxmox/issues/168)) ([cb4cef8](https://github.com/JacobPEvans/terraform-proxmox/commit/cb4cef8eda1d531b89648ef33fc277e14a4b7ce5))
* auto-enable squash merge on all PRs when opened ([#144](https://github.com/JacobPEvans/terraform-proxmox/issues/144)) ([80d0ce8](https://github.com/JacobPEvans/terraform-proxmox/commit/80d0ce884e2a0d5bda0dd733cc27e5a9b793c059))
* **ci:** unified issue dispatch pattern with AI-created issue support ([#131](https://github.com/JacobPEvans/terraform-proxmox/issues/131)) ([7484143](https://github.com/JacobPEvans/terraform-proxmox/commit/74841430c3f0888ecfc698acc9754fe613b6e089))
* consolidate Splunk Docker deployment to ansible-splunk ([#90](https://github.com/JacobPEvans/terraform-proxmox/issues/90)) ([b26a848](https://github.com/JacobPEvans/terraform-proxmox/commit/b26a84878091ef00d9bba25b4e299e365bd2cb4f))
* **copilot:** add Copilot coding agent support + CI fail issue workflow ([#143](https://github.com/JacobPEvans/terraform-proxmox/issues/143)) ([64d6f43](https://github.com/JacobPEvans/terraform-proxmox/commit/64d6f4359f2ae6cad54d98225daf53dfcac88b01))
* create ansible inventory export script ([#88](https://github.com/JacobPEvans/terraform-proxmox/issues/88)) ([55a878d](https://github.com/JacobPEvans/terraform-proxmox/commit/55a878d03b138e4f25a9864da679dbcf1326b51d))
* disable automatic triggers on Claude-executing workflows ([41177a5](https://github.com/JacobPEvans/terraform-proxmox/commit/41177a5ae5e34dc6b5e0b86196180c346fb5be09))
* **firewall:** add netflow security group for UDP 2055 ([#93](https://github.com/JacobPEvans/terraform-proxmox/issues/93)) ([f742ab9](https://github.com/JacobPEvans/terraform-proxmox/commit/f742ab93186e71688ea4797232204919ee67dd6a))
* fuse LXC feature, dynamic container module, SOPS ssh username ([#134](https://github.com/JacobPEvans/terraform-proxmox/issues/134)) ([b66a4bc](https://github.com/JacobPEvans/terraform-proxmox/commit/b66a4bc427903268bc46027c9b3e3fbab27ee05b))
* **gh-aw:** add autonomous agentic workflows (Copilot engine) ([#151](https://github.com/JacobPEvans/terraform-proxmox/issues/151)) ([156120c](https://github.com/JacobPEvans/terraform-proxmox/commit/156120ca9add9b3e17d9c8fcc1de57b2d3d93a68))
* implement Docker-based Splunk VM with UniFi syslog ingestion ([#83](https://github.com/JacobPEvans/terraform-proxmox/issues/83)) ([f1fb448](https://github.com/JacobPEvans/terraform-proxmox/commit/f1fb448b702bdb2c858a22ca8a16603a21940bd0))
* **packer:** add systemd restart policy for Splunk service ([#79](https://github.com/JacobPEvans/terraform-proxmox/issues/79)) ([c84bebe](https://github.com/JacobPEvans/terraform-proxmox/commit/c84bebee7928c9393541d267b6cb4e24f91b1c9d))
* **pipeline:** add static IPs, docker_vms output, testing, and validation ([#99](https://github.com/JacobPEvans/terraform-proxmox/issues/99)) ([28a08c3](https://github.com/JacobPEvans/terraform-proxmox/commit/28a08c3ec33efc77b8e1adc0e25e9622e798f6eb))
* **renovate:** extend shared preset for org-wide auto-merge rules ([#148](https://github.com/JacobPEvans/terraform-proxmox/issues/148)) ([8a93126](https://github.com/JacobPEvans/terraform-proxmox/commit/8a9312614cdf6b7840f78130a217f79bf76aa6ad))
* split config into deployment.json (plaintext) + tiny SOPS + derived networks ([#129](https://github.com/JacobPEvans/terraform-proxmox/issues/129)) ([21f40dd](https://github.com/JacobPEvans/terraform-proxmox/commit/21f40dd805328a459afe186c736c74eaa30777f3))
* switch to ai-workflows reusable workflows ([#108](https://github.com/JacobPEvans/terraform-proxmox/issues/108)) ([c189b53](https://github.com/JacobPEvans/terraform-proxmox/commit/c189b53324501da42fac7134ec258262f8344db2))
* **terraform:** add vga_type support and env-specific tfvars loading ([#75](https://github.com/JacobPEvans/terraform-proxmox/issues/75)) ([1dd4710](https://github.com/JacobPEvans/terraform-proxmox/commit/1dd4710aa1673bfde98fa369a82d78f328dd2bea))


### Bug Fixes

* add splunk VM lifecycle protection and remove dead variables ([#115](https://github.com/JacobPEvans/terraform-proxmox/issues/115)) ([134e3eb](https://github.com/JacobPEvans/terraform-proxmox/commit/134e3ebf699e367bcf3835667c5232f75d82dc62))
* address devShell review feedback ([#155](https://github.com/JacobPEvans/terraform-proxmox/issues/155)) ([40b3947](https://github.com/JacobPEvans/terraform-proxmox/commit/40b3947afd806ed953f68657b4a4b86674b9fb20))
* address devShell review feedback ([#156](https://github.com/JacobPEvans/terraform-proxmox/issues/156)) ([0c6ca50](https://github.com/JacobPEvans/terraform-proxmox/commit/0c6ca506525d21a43a7e1946a7af5badf7ffc3b0))
* bump ai-workflows callers to v0.2.9 and add OIDC permissions ([#120](https://github.com/JacobPEvans/terraform-proxmox/issues/120)) ([0bb4a6c](https://github.com/JacobPEvans/terraform-proxmox/commit/0bb4a6c116b1dd41c201537ccc07f5f5e41515fb))
* bump all ai-workflows callers to v0.2.6 and add id-token:write ([#119](https://github.com/JacobPEvans/terraform-proxmox/issues/119)) ([3e6b4ef](https://github.com/JacobPEvans/terraform-proxmox/commit/3e6b4ef772a295315e727b419f5082d34ab393f1))
* bump all callers to ai-workflows v0.2.3 with explicit permissions ([#118](https://github.com/JacobPEvans/terraform-proxmox/issues/118)) ([781e621](https://github.com/JacobPEvans/terraform-proxmox/commit/781e6212ff8b9a3a6a7bdff5b5813320f973363f))
* **ci:** add dispatch pattern for post-merge and bot guard for triage ([#127](https://github.com/JacobPEvans/terraform-proxmox/issues/127)) ([64f2bcd](https://github.com/JacobPEvans/terraform-proxmox/commit/64f2bcda03cecfa6a470ef1314528e7b9ea85070))
* correct CIDR notation from /32 to /24 for standard LAN hosts ([32a5fc7](https://github.com/JacobPEvans/terraform-proxmox/commit/32a5fc7b910b5a6229b9c5200535be608edc9dc2))
* **docs:** replace leaked 10.0.1.x IPs with 192.168.1.x placeholders ([f45d476](https://github.com/JacobPEvans/terraform-proxmox/commit/f45d47652876434d862ac1f4c1fa39712e60e23b))
* **docs:** use /32 subnet mask and correct RFC reference ([41bfbd1](https://github.com/JacobPEvans/terraform-proxmox/commit/41bfbd1f2014ce30784aa4c6983f6fb05f99c1b6))
* **firewall:** add cluster firewall resource to enable VM-level rules ([#92](https://github.com/JacobPEvans/terraform-proxmox/issues/92)) ([98be51f](https://github.com/JacobPEvans/terraform-proxmox/commit/98be51f980dad1da118fe847358d61203e461ec3))
* **firewall:** add missing pipeline container port rules ([#114](https://github.com/JacobPEvans/terraform-proxmox/issues/114)) ([7918acf](https://github.com/JacobPEvans/terraform-proxmox/commit/7918acf55ff1980b584ee15e091d4bd87ef32c33))
* Packer template ID 9200 for Splunk Docker ([#91](https://github.com/JacobPEvans/terraform-proxmox/issues/91)) ([5f1f7d8](https://github.com/JacobPEvans/terraform-proxmox/commit/5f1f7d85fe78d4540617017fa15756f2a0a64dd3))
* remove .envrc from git tracking ([a714a89](https://github.com/JacobPEvans/terraform-proxmox/commit/a714a891153e6c1a6717d25f5910344ca90dcdec))
* remove blanket auto-merge workflow ([#171](https://github.com/JacobPEvans/terraform-proxmox/issues/171)) ([7920027](https://github.com/JacobPEvans/terraform-proxmox/commit/79200277f3a9d50e4616211dac077a647b26c96f))
* **splunk:** increase resources and fix data disk setup ([#110](https://github.com/JacobPEvans/terraform-proxmox/issues/110)) ([d0cd071](https://github.com/JacobPEvans/terraform-proxmox/commit/d0cd0713cf19d3facd6d4988b299bd7ba2c7ea19))
* use coalesce() for container IP derivation fallback ([#84](https://github.com/JacobPEvans/terraform-proxmox/issues/84)) ([be39d8e](https://github.com/JacobPEvans/terraform-proxmox/commit/be39d8e61aa16b14cc7bc1335f377e0fec2e2b81))
* use SPLUNK_ADMIN_PASSWORD envvar name to match Doppler ([#95](https://github.com/JacobPEvans/terraform-proxmox/issues/95)) ([3531043](https://github.com/JacobPEvans/terraform-proxmox/commit/3531043a8dac0025887b13e1a150ed05828f11a7))

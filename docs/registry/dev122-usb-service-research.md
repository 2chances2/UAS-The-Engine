# UAS DEV122 local supplement — USB service interface research
2026-12-14. No GitHub push. No hardware connection or boot transition performed.
Reference TCL 75Q750G G05/C05 T615T02 MT9615. Exact physical PCB not yet confirmed.
OEM Q750G quick-start guide describes USB as peripheral/media port; manufacturer recovery support confirms model-specific USB update pathway, not USB serial/device mode.
https://www.tcl.com/usca/content/dam/tcl/product/home-theater/q-series/qsg-q-series/Q750G%20QSG.pdf
https://support.tcl.com/en_US/us-googletv-troubleshooting/how-to-troubleshoot-a-tcl-google-tv-in-recovery-mode
OEM C745 European MT15 user manual page 5 diagram visually inspected: an HDMI connector is labeled Service port; USB 2.0 is separate. Related platform evidence only, not Q750G proof.
https://www.tcl.com/content/dam/brandsite/region/europe/products/tv/c-series/c745/downloads/um/tcl-mt15-en-c745.pdf#page=5
TCL RT41XB1 and MT21TB7/MT9221 service documents describe serial manufacturing diagnostic equipment. Different platforms, no electrical or protocol inference.
MT9615 related manuals listed but gated: Manual_Service_98C735_MT15HT4-AP.pdf, Manual_Service_55UHD_MT15HB3-LA.pdf, Manual_Service_65UHD_MT15HB3-LA.pdf. Not downloaded/read.
https://www.mundotecnico.info/viewtopic.php?t=25297
https://www.mundotecnico.info/viewtopic.php?t=23968
Parts listings associate MT15H9 / 40-MT15H9-MAC2HG / 11602-500776 with Q750G and 75C745; catalog association only. Exact regional assembly/panel/project validation necessary.
https://tvpartstoday.com/products/30800-000879-tcl-main-board-40-mt15h9-mac2hg-11602-500776-65q750g
https://tvpartsoz.com.au/products/genuine-tcl-75c745-main-board-mt15h9-mt9615-11602-500776-40-mt15h9-mac2hg
Official TCL self-repair program requests repair manual through support: https://support.tcl.com/self-repair-options?kb_language=en_US
Next evidence: exact service manual for 75Q750G / MT15HA9-NA candidate / actual board revision; supported USB host/device diagnostic function and OEM service tools. Do not connect two powered USB host ports or undocumented adapters. USB UART, firmware recovery and Fastboot are separate. Existing 130 assignment counts and published DEV120 unchanged.

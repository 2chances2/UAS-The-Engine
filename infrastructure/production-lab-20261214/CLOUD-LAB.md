# Cloud firmware processing laboratory

Manual, private-repository workflow: [.github/workflows/firmware-cloud-lab.yml](../../.github/workflows/firmware-cloud-lab.yml).

Original ZIPs stay on the TV/USB and authorized private cloud backup. Do not store OEM binaries or extracted proprietary files in Git history, releases or Actions artifacts. The runner downloads one identical source archive directly from the official public Yandex API, verifies pinned size/SHA-256, inventories entries, optionally streams decompressed members for SHA-256 without writing extracted images, and retains only a bounded 20 MiB metadata report for one day. No binary execution, flashing, security bypass or public distribution.

Prerequisites: verified original preservation, explicit dispatch approval, available Actions allowance and zero-spend controls. Run V305 first, then V302/V297/V295/V291 individually. No scheduled or push trigger. Standard Linux runners have 14 GB nominal SSD; free space is checked before download. Inventory flags expanded-size limits and unsafe paths. Nested container unpacking and actual selective extraction remain separate qualification stages. No cloud mirror has been created by this workflow. No workflow dispatch or runner execution verified yet.

Official limits: https://docs.github.com/en/actions/reference/runners/github-hosted-runners and https://docs.github.com/en/billing/reference/product-usage-included. Source: docs/firmware/yandex-t615t02.json. Preserve existing releases and queue.

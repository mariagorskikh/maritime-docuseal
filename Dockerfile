# DocuSeal (open-source DocuSign alternative) packaged for Maritime micro-VMs.
#
# Maritime's Firecracker init (/sbin/maritime-init) is a #!/bin/bash + python3
# script. DocuSeal's upstream image is Alpine (musl, no /bin/bash, no python3),
# so the stock image kernel-panics on boot ("init failed error -2"). This thin
# layer adds bash + python3 so the micro-VM init can exec, then inherits
# DocuSeal's own ENTRYPOINT/CMD (Puma on $PORT) unchanged.
FROM docuseal/docuseal:latest

USER root
RUN if command -v apk >/dev/null 2>&1; then \
        apk add --no-cache bash python3 coreutils procps; \
    elif command -v apt-get >/dev/null 2>&1; then \
        apt-get update && apt-get install -y --no-install-recommends bash python3 coreutils procps && rm -rf /var/lib/apt/lists/*; \
    fi && \
    /bin/bash -c 'echo "bash OK: $(bash --version | head -1)"' && \
    python3 --version

# DocuSeal stores its SQLite DB + uploaded files under /data — which Maritime
# mounts as the agent's persistent volume, so signed documents survive
# sleep/wake/redeploy. ENTRYPOINT/CMD/PORT are inherited from the base image.

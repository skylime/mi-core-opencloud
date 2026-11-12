
log "Set OpenCloud configurations globally"
OC_SERVICE="svc:/application/opencloud:default"
OC_CONFIG_DIR="/var/db/opencloud/config"
OC_BASE_DATA_PATH="/var/db/opencloud/data"
OC_DOMAIN=$(hostname)
OC_LOG_LEVEL="info"

log "Use 1/2 of the memory for GO / OpenCloud"
GOMEMLIMIT=$(kstat -c zone_memory_cap -s physcap -p | cut -f2 | awk '{ printf "%d", $1/1024/1024/2 }')

log "Be sure all folders exists with correct permissions"
mkdir -p "${OC_CONFIG_DIR}" "${OC_BASE_DATA_PATH}"
chown opencloud:opencloud "${OC_CONFIG_DIR}" "${OC_BASE_DATA_PATH}"

# Insecure is used because tls is handled by NGINX. All other connection and
# communication is internal (localhost) without any tls required.
if [ ! -e "${OC_CONFIG_DIR}/opencloud.yaml" ]; then
  log "Create initial opencloud configuration file if not exists"
  OC_ADMIN_INITIAL_PW=$(/opt/core/bin/mdata-create-password.sh -m oc_admin_initial_pw)
  GOMEMLIMIT="${GOMEMLIMIT}MiB" OC_BASE_DATA_PATH=${OC_BASE_DATA_PATH} opencloud init \
    --admin-password "${OC_ADMIN_INITIAL_PW}" \
    --config-path "${OC_CONFIG_DIR}" \
    --insecure "true"
  chown opencloud:opencloud "${OC_CONFIG_DIR}/opencloud.yaml"
fi

log "Set required environment variables in service file"
svccfg -s "${OC_SERVICE}" setprop start/environment = \
    astring: '("OC_LOG_LEVEL='${OC_LOG_LEVEL}'" "OC_URL=https://'${OC_DOMAIN}'" "GOMEMLIMIT='${GOMEMLIMIT}'MiB" "OC_CONFIG_DIR='${OC_CONFIG_DIR}'" "OC_BASE_DATA_PATH='${OC_BASE_DATA_PATH}'" "PROXY_DEBUG_ADDR=127.0.0.1:9205")'
svcadm refresh "${OC_SERVICE}"

log "Enable OpenCloud service"
svcadm enable -r svc:/application/opencloud:default

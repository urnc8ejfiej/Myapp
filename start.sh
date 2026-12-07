#!/bin/bash
set -e

export NGINX_PORT=${PORT:-3000}

export MYAPP_HOME=/opt/myapp
export MYAPP_DB_DIR=/etc/myapp
export MYAPP_LOG_DIR=/var/log/myapp

export PANEL_PORT=${PANEL_PORT:-38421}
export SUB_PORT=${SUB_PORT:-47512}
export XRAY_FALLBACK_PORT=${XRAY_FALLBACK_PORT:-8080}

export WEB_PATH=${WEB_BASE_PATH:-/x9k2m7p4/}
[[ "${WEB_PATH}" != /* ]] && WEB_PATH="/${WEB_PATH}"
[[ "${WEB_PATH}" != */ ]] && WEB_PATH="${WEB_PATH}/"
export WEB_PATH

export INBOUND_PATH=${INBOUND_PATH:-/api}
[[ "${INBOUND_PATH}" != /* ]] && INBOUND_PATH="/${INBOUND_PATH}"

# خاموش کردن آپدیت چکر با متغیرهای محیطی
export XUI_ENABLE_UPDATE_CHECK=false
export XUI_AUTO_UPDATE=false

mkdir -p ${MYAPP_DB_DIR} ${MYAPP_LOG_DIR}

# انتقال دیتابیس قدیمی (اگر وجود داشت)
if [ -f ${MYAPP_DB_DIR}/x-ui.db ] && [ ! -f ${MYAPP_DB_DIR}/myapp.db ]; then
    mv ${MYAPP_DB_DIR}/x-ui.db ${MYAPP_DB_DIR}/myapp.db
fi

cd ${MYAPP_HOME}

./myapp setting -port ${PANEL_PORT} -webBasePath "${WEB_PATH}" || true
./myapp setting -subPort ${SUB_PORT} || true
./myapp setting -listenIP 127.0.0.1 || true

# ساخت کانفیگ nginx
envsubst '${NGINX_PORT} ${PANEL_PORT} ${SUB_PORT} ${XRAY_FALLBACK_PORT} ${WEB_PATH} ${INBOUND_PATH}' \
    < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# اجرای پنل در پس‌زمینه
./myapp &
sleep 3

# اجرای nginx
nginx -t
exec nginx -g "daemon off;"

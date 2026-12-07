#!/bin/bash
set -e

echo "🚀 Starting MyApp + nginx reverse proxy..."

export NGINX_PORT=${PORT:-3000}
export MYAPP_HOME=/opt/myapp
export MYAPP_DB_DIR=/etc/myapp
export MYAPP_LOG_DIR=/var/log/myapp

mkdir -p ${MYAPP_DB_DIR} ${MYAPP_LOG_DIR}

# ✅ rename دیتابیس قدیمی (اگه وجود داشت)
if [ -f ${MYAPP_DB_DIR}/x-ui.db ] && [ ! -f ${MYAPP_DB_DIR}/myapp.db ]; then
    echo "🔁 Migrating x-ui.db → myapp.db"
    mv ${MYAPP_DB_DIR}/x-ui.db ${MYAPP_DB_DIR}/myapp.db
fi

cd ${MYAPP_HOME}

echo "🔧 Applying panel settings via CLI..."
./myapp setting -port 2053 -webBasePath /kirkhar/ || true

# ✅ غیرفعال کردن آپدیت‌چکر از توی دیتابیس (بعد از اولین اجرا)
if [ -f ${MYAPP_DB_DIR}/myapp.db ]; then
    echo "🚫 Disabling update checker in DB..."
    sqlite3 ${MYAPP_DB_DIR}/myapp.db "
        UPDATE settings SET value='false'
        WHERE key IN (
            'enableUpdateCheck','panelUpdate','autoUpdate',
            'xrayAutoUpdate','updateCheck','enableAutoUpdate'
        );
    " || true
fi

echo "🔧 Building nginx.conf for port: $NGINX_PORT"
envsubst '${NGINX_PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

echo "▶️  Starting myapp in background..."
./myapp &
MYAPP_PID=$!

# ⏳ صبر تا دیتابیس ساخته بشه (اولین اجرا)
for i in $(seq 1 10); do
    [ -f ${MYAPP_DB_DIR}/myapp.db ] && break
    sleep 1
done

# ✅ بعد از ساخت دیتابیس، دوباره آپدیت‌چکر رو خاموش کن
if [ -f ${MYAPP_DB_DIR}/myapp.db ]; then
    sqlite3 ${MYAPP_DB_DIR}/myapp.db "
        UPDATE settings SET value='false'
        WHERE key IN (
            'enableUpdateCheck','panelUpdate','autoUpdate',
            'xrayAutoUpdate','updateCheck','enableAutoUpdate'
        );
    " || true
fi

echo "▶️  Starting nginx in foreground on port $NGINX_PORT..."
nginx -t
exec nginx -g "daemon off;"

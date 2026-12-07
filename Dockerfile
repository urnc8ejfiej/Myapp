FROM alpine:3.19

RUN apk add --no-cache \
    curl bash ca-certificates socat tzdata sqlite nginx gettext \
    && ln -sf /usr/share/zoneinfo/Asia/Tehran /etc/localtime

# مسیرهای دلخواه
ENV MYAPP_HOME=/opt/myapp \
    MYAPP_DB_DIR=/etc/myapp \
    MYAPP_LOG_DIR=/var/log/myapp

RUN mkdir -p ${MYAPP_HOME} ${MYAPP_DB_DIR} ${MYAPP_LOG_DIR}

# دانلود و نصب 3x-ui در مسیر جدید
RUN curl -L https://github.com/mhsanaei/3x-ui/releases/download/v2.9.4/x-ui-linux-amd64.tar.gz -o /tmp/x.tar.gz \
    && tar -xzf /tmp/x.tar.gz -C /opt/ \
    && rm /tmp/x.tar.gz

# ساختار tar ممکنه x-ui/ یا x-ui-linux-amd64/ باشه — هر دو رو پوشش می‌دهیم
RUN set -e; \
    if [ -d /opt/x-ui ]; then SRC=/opt/x-ui; \
    elif [ -d /opt/x-ui-linux-amd64 ]; then SRC=/opt/x-ui-linux-amd64; \
    else echo "unexpected tar structure" && ls -la /opt && exit 1; fi; \
    mv $SRC/* ${MYAPP_HOME}/ \
    && rmdir $SRC \
    && mv ${MYAPP_HOME}/x-ui ${MYAPP_HOME}/myapp \
    && chmod +x ${MYAPP_HOME}/myapp

# symlink برای مسیرهای هاردکدشده در سورس
RUN ln -sf ${MYAPP_HOME} /usr/local/x-ui \
    && ln -sf ${MYAPP_DB_DIR} /etc/x-ui \
    && ln -sf ${MYAPP_LOG_DIR} /var/log/x-ui

# 🚫 بلاک کردن آپدیت‌چکر (GitHub)
RUN echo "127.0.0.1 api.github.com" >> /etc/hosts \
    && echo "127.0.0.1 github.com" >> /etc/hosts \
    && echo "127.0.0.1 raw.githubusercontent.com" >> /etc/hosts \
    && echo "127.0.0.1 objects.githubusercontent.com" >> /etc/hosts

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY start.sh /start.sh
RUN chmod +x /start.sh

CMD ["/start.sh"]

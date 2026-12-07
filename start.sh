FROM alpine:3.19

RUN apk add --no-cache \
    curl bash ca-certificates socat tzdata sqlite nginx gettext \
    && ln -sf /usr/share/zoneinfo/Asia/Tehran /etc/localtime

ENV MYAPP_HOME=/opt/myapp \
    MYAPP_DB_DIR=/etc/myapp \
    MYAPP_LOG_DIR=/var/log/myapp

RUN mkdir -p ${MYAPP_HOME} ${MYAPP_DB_DIR} ${MYAPP_LOG_DIR}

RUN curl -L https://github.com/mhsanaei/3x-ui/releases/download/v2.9.4/x-ui-linux-amd64.tar.gz -o /tmp/x.tar.gz \
    && tar -xzf /tmp/x.tar.gz -C /opt/ \
    && rm /tmp/x.tar.gz

RUN set -e; \
    if [ -d /opt/x-ui ]; then SRC=/opt/x-ui; \
    elif [ -d /opt/x-ui-linux-amd64 ]; then SRC=/opt/x-ui-linux-amd64; \
    else echo "unexpected tar structure" && ls -la /opt && exit 1; fi; \
    mv $SRC/* ${MYAPP_HOME}/ \
    && rmdir $SRC \
    && mv ${MYAPP_HOME}/x-ui ${MYAPP_HOME}/myapp \
    && chmod +x ${MYAPP_HOME}/myapp

RUN ln -sf ${MYAPP_HOME} /usr/local/x-ui \
    && ln -sf ${MYAPP_DB_DIR} /etc/x-ui \
    && ln -sf ${MYAPP_LOG_DIR} /var/log/x-ui

RUN echo "127.0.0.1 api.github.com" >> /etc/hosts \
    && echo "127.0.0.1 github.com" >> /etc/hosts \
    && echo "127.0.0.1 raw.githubusercontent.com" >> /etc/hosts \
    && echo "127.0.0.1 objects.githubusercontent.com" >> /etc/hosts

RUN mkdir -p /usr/share/nginx/html && \
    printf '%s\n' \
    '<!DOCTYPE html>' \
    '<html lang="en">' \
    '<head>' \
    '  <meta charset="UTF-8">' \
    '  <meta name="viewport" content="width=device-width, initial-scale=1.0">' \
    '  <title>Welcome</title>' \
    '  <style>body{font-family:sans-serif;max-width:800px;margin:40px auto;padding:0 20px;color:#333}h1{color:#0066cc}</style>' \
    '</head>' \
    '<body>' \
    '  <h1>Welcome to Our Service</h1>' \
    '  <p>This is a simple web service. Please contact support for more information.</p>' \
    '</body>' \
    '</html>' \
    > /usr/share/nginx/html/index.html

COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY start.sh /start.sh
RUN chmod +x /start.sh

CMD ["/start.sh"]

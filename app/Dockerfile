FROM nginx:1.25-alpine

LABEL org.opencontainers.image.source="portfolio-ecs-ec2" \
  org.opencontainers.image.description="Static portfolio served by Nginx on ECS EC2."

RUN rm -rf /usr/share/nginx/html/*

COPY nginx.conf /etc/nginx/nginx.conf
COPY index.html /usr/share/nginx/html/index.html
COPY styles.css /usr/share/nginx/html/styles.css

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/healthz || exit 1

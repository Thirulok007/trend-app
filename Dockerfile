FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY dist /usr/share/nginx/html
RUN mkdir -p /usr/share/nginx/html/undefined/images && cd /usr/share/nginx/html/assets && for f in p_img*-*.png; do cp $f ../undefined/images/${f%%-*}.png; done

FROM nginx:alpine
COPY dist /usr/share/nginx/html
RUN sed -i 's/listen  *80;/listen 3000;/' /etc/nginx/conf.d/default.conf
RUN cd /usr/share/nginx/html/assets && for f in p_img*-*.png; do n=$(echo "$f" | sed -E 's/^([^-]+)-.*$/\1.png/'); cp "$f" "../$n"; done
EXPOSE 3000
# A tiny HTTP server: BusyBox's httpd on port 8080.
FROM busybox:1.36
RUN mkdir -p /www && echo "hello from the container" > /www/index.html
EXPOSE 8080
CMD ["httpd", "-f", "-p", "8080", "-h", "/www"]

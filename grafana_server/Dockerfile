FROM grafana/grafana:8.3.0

USER root

RUN apk add --no-cache curl vim sqlite

RUN echo "FLAG{Buen trabajo. ¡me has encontrado!}" > /etc/flag.txt

COPY grafana.db /var/lib/grafana/grafana.db

RUN chown 472:472 /var/lib/grafana/grafana.db
RUN chmod 644 /var/lib/grafana/grafana.db

COPY start-route.sh /usr/local/bin/start-route.sh
RUN chmod 755 /usr/local/bin/start-route.sh
ENTRYPOINT ["/usr/local/bin/start-route.sh"]

EXPOSE 3000

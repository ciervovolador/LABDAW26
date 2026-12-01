FROM mailserver/docker-mailserver:16.0.1@sha256:07ca4355588a11a6fc8ba647ad06425a71acd21aca56c45fb52c30eeff1b0f58

COPY start-route.sh /usr/local/bin/start-route.sh
RUN chmod 755 /usr/local/bin/start-route.sh

ENTRYPOINT ["/usr/local/bin/start-route.sh"]
CMD ["supervisord", "-c", "/etc/supervisor/supervisord.conf"]

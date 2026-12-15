FROM yourls:1.10.6-apache
RUN a2enmod remoteip
COPY --chmod=755 railway-entrypoint.sh /usr/local/bin/railway-entrypoint
COPY setup.php notice.php /opt/
COPY railway.conf /etc/apache2/conf-enabled/railway.conf
ENTRYPOINT ["railway-entrypoint"]

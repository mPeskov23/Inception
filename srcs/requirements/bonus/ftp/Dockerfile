FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    vsftpd \
    bash \
    && rm -rf /var/lib/apt/lists/*

COPY conf/vsftpd.conf /etc/vsftpd.conf
COPY tools/ftp_setup.sh /usr/local/bin/ftp_setup.sh

RUN chmod +x /usr/local/bin/ftp_setup.sh

EXPOSE 21 40000-40005

ENTRYPOINT ["/usr/local/bin/ftp_setup.sh"]

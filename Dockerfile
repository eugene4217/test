FROM ubuntu/apache2
RUN apt update && \
 apt upgrade -y && \
 apt install -y \
 curl \
 wget \
 vim \
 jq \
 make \
 htop \
 net-tools \
 iproute2 \
 dnsutils && \
 apt clean && rm -rf /var/lib/apt/lists/*

EXPOSE 80


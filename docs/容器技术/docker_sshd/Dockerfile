FROM centos:7.6.1810
RUN yum install -y openssh-server net-tools less && \
ssh-keygen -q -C '' -N '' -t rsa -f /etc/ssh/ssh_host_rsa_key && \
ssh-keygen -q -C '' -N '' -t dsa -f /etc/ssh/ssh_host_dsa_key && \
ssh-keygen -q -C '' -N '' -t ecdsa -f /etc/ssh/ssh_host_ecdsa_key && \
ssh-keygen -q -C '' -N '' -t ed25519 -f /etc/ssh/ssh_host_ed25519_key && \
echo "root:123123"|chpasswd
ADD docker-entrypoint.sh /docker-entrypoint.sh
EXPOSE 22
ENTRYPOINT ["/docker-entrypoint.sh"]

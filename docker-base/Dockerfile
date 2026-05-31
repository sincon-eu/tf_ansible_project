# Minimal Ubuntu image that Ansible can manage:
# needs sshd (for connection) and python3 (Ansible's requirement on target).
FROM ubuntu:22.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        openssh-server \
        python3 \
        sudo && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir -p /var/run/sshd /root/.ssh && \
    chmod 700 /root/.ssh

# Public key is injected at build time
ARG SSH_PUBKEY
RUN echo "${SSH_PUBKEY}" > /root/.ssh/authorized_keys && \
    chmod 600 /root/.ssh/authorized_keys

# Allow root login via key only
RUN sed -i 's/#*PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config && \
    sed -i 's/#*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

EXPOSE 22 80
CMD ["/usr/sbin/sshd", "-D"]

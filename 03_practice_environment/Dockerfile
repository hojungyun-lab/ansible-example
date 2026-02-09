FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# 필수 패키지 설치
RUN apt-get update && apt-get install -y \
    openssh-server \
    python3 \
    python3-apt \
    sudo \
    vim \
    curl \
    net-tools \
    iproute2 \
    && rm -rf /var/lib/apt/lists/*

# SSH 디렉토리 생성
RUN mkdir /var/run/sshd

# root 비밀번호 설정 (실습용)
RUN echo 'root:ansible' | chpasswd

# ansible 사용자 생성 (sudo 권한 포함)
RUN useradd -m -s /bin/bash -G sudo ansible \
    && echo 'ansible:ansible' | chpasswd \
    && echo 'ansible ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# SSH 설정
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# ansible 사용자 SSH 디렉토리
RUN mkdir -p /home/ansible/.ssh \
    && chmod 700 /home/ansible/.ssh \
    && chown ansible:ansible /home/ansible/.ssh

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]

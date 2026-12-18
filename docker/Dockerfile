# Build environment for ONLYOFFICE Desktop Editors (upstream-tested OS: Ubuntu 24.04).
FROM ubuntu:24.04
ARG UID=1000
ARG GID=1000
ENV TZ=Etc/UTC DEBIAN_FRONTEND=noninteractive
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone \
 && apt-get -y update \
 && apt-get -y install sudo python3 python-is-python3 tar wget curl git ca-certificates ninja-build \
 && (userdel -r ubuntu 2>/dev/null || true) \
 && groupadd -g $GID builder && useradd -m -u $UID -g $GID -s /bin/bash builder \
 && echo 'builder ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/builder && chmod 0440 /etc/sudoers.d/builder
USER builder
WORKDIR /src/build_tools/tools/linux
CMD ["sleep", "infinity"]

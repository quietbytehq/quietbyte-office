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
# Official ninja release binary: runs with the Ubuntu 16 sysroot libstdc++ (Ubuntu 24 ninja does not)
RUN curl -sSL -o /tmp/ninja-linux.zip https://github.com/ninja-build/ninja/releases/download/v1.12.1/ninja-linux.zip \
 && echo "6f98805688d19672bd699fbbfa2c2cf0fc054ac3df1f0e6a47664d963d530255  /tmp/ninja-linux.zip" | sha256sum -c - \
 && python3 -c "import zipfile; zipfile.ZipFile('/tmp/ninja-linux.zip').extractall('/usr/local/bin')" \
 && chmod 755 /usr/local/bin/ninja && rm /tmp/ninja-linux.zip
USER builder
WORKDIR /src/build_tools/tools/linux
CMD ["sleep", "infinity"]

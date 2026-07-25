#!/bin/sh
set -e
set -o noglob
########################################################################
REGISTRY_VERSION=${REGISTRY_VERSION:-"3.1.1"}
INSTALL_URL=${INSTALL_URL:-"https://renlm.github.io"}
INSTALL_INI="${INSTALL_URL}/install/registry/${REGISTRY_VERSION}/install.ini"
DOWNLOAD_SKIP=${DOWNLOAD_SKIP:-false}
DOCKER_ROOT=${DOCKER_ROOT:-"/data"}
REGISTRY_HOME=${DOCKER_ROOT}/deploy/registry
REGISTRY_USER=${REGISTRY_USER:-"registry@local"}
REGISTRY_PORT=${REGISTRY_PORT:-"5000"}
DOCKER_IPTABLES=${DOCKER_IPTABLES:-true}
# 存储驱动
# filesystem: 本地存储
# s3: 云存储
REGISTRY_STORAGE=${REGISTRY_STORAGE:-"filesystem"}
# 执行模式
# INSTALL: 安装
# PKG: 生成离线安装包
MODE=${MODE:-"INSTALL"}
# CPU 指令集架构
# auto: 根据服务器自动识别
# [ ARCH_ALIAS=amd64 ] x86_64: Intel/AMD 阵营的 64 位
# [ ARCH_ALIAS=arm64 ] aarch64: ARM 阵营的 64 位
ARCH=${ARCH:-"auto"}
### 一键安装
# $ curl -sfL https://renlm.github.io/sh/docker-registry.sh | DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
# $ curl -sfL https://renlm.github.io/sh/docker-registry.sh | DOCKER_ROOT=/data DOCKER_IPTABLES=true REGISTRY_STORAGE=s3 sh
########################################################################
###### 离线模式
### 生成离线安装包
# $ curl -sfL https://renlm.github.io/sh/docker-registry.sh | MODE=PKG ARCH=x86_64 sh
# $ curl -sfL https://renlm.github.io/sh/docker-registry.sh | MODE=PKG ARCH=aarch64 sh
### 上传离线安装包
### 解压离线安装包
# $ tar -zxvf docker-registry.x86_64.tar.gz
# $ tar -zxvf docker-registry.aarch64.tar.gz
### 离线安装
# $ cat docker-registry/install.sh | DOWNLOAD_SKIP=true DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
########################################################################
# 颜色代码
_RED_='\033[0;31m'    # 红色
_GREEN_='\033[0;32m'  # 绿色
_YELLOW_='\033[0;33m' # 黄色
_NC_='\033[0m'        # 重置

# --- helper functions for logs ---
info()
{
  printf "[ ${_GREEN_}INFO${_NC_} ] $@\n"
}
warn()
{
  printf "[ ${_YELLOW_}WARN${_NC_} ] $@\n" >&2
}
fatal()
{
  printf "[ ${_RED_}ERROR${_NC_} ] $@\n" >&2
  exit 1
}

# --- download from url ---
download() {
  [ $# -eq 2 ] || fatal 'download needs exactly 2 arguments'
  
  # 读取本地文件
  if $DOWNLOAD_SKIP; then
    if [ ! -f $1 ]; then
      fatal "请上传文件：$1"
    else
      info "读取本地文件：$1"
    fi
  # 下载软件包
  else
    # Disable exit-on-error so we can do custom error messages on failure
    set +e

    # Default to a failure status
    status=1
    case $DOWNLOADER in
      curl)
        printf "[ ${_GREEN_}下载${_NC_} ] curl -o $1 -sfL $2\n"
        mkdir -p ${1%/*}
        curl -o $1 -sfL $2
        status=$?
      ;;
      wget)
        printf "[ ${_GREEN_}下载${_NC_} ] wget -qO $1 $2\n"
        mkdir -p ${1%/*}
        wget -qO $1 $2
        status=$?
      ;;
      *)
        # Enable exit-on-error for fatal to execute
        set -e
        fatal "Incorrect executable '$DOWNLOADER'"
      ;;
    esac

    # Re-enable exit-on-error
    set -e

    # Abort if download command failed
    [ $status -eq 0 ] || fatal 'Download failed'
  fi
}

# 参数校验
if [ "$MODE" = INSTALL ] || [ "$MODE" = PKG ]; then
  if [ "$MODE" = PKG ]; then
    DOWNLOAD_SKIP=false
  fi
  {
    info "MODE: $MODE"
    info "DOWNLOAD_SKIP: $DOWNLOAD_SKIP"
  }
else
  fatal "Unknown MODE: $MODE, INSTALL or PKG"
fi
if [ "$ARCH" = auto ] || [ "$ARCH" = x86_64 ] || [ "$ARCH" = aarch64 ]; then
  if [ "$ARCH" = auto ]; then
    if uname -m | grep -q aarch64; then
      ARCH=aarch64
    else
      ARCH=x86_64
    fi
  fi
  if [ "$ARCH" = aarch64 ]; then
    ARCH_ALIAS=arm64
    ARCH_ALIAS_UPPER=ARM64
  fi
  if [ "$ARCH" = x86_64 ]; then
    ARCH_ALIAS=amd64
    ARCH_ALIAS_UPPER=AMD64
  fi
  {
    info "ARCH: $ARCH"
    info "ARCH_ALIAS: $ARCH_ALIAS"
    info "ARCH_ALIAS_UPPER: $ARCH_ALIAS_UPPER"
  }
else
  fatal "Unknown ARCH: $ARCH, auto or x86_64 or aarch64"
fi

install_ini() {
  touch ~/.bashrc
  INSTALL_TIME=$(date +"%Y-%m-%d %H:%M:%S.%N")
  download ${DOWNLOADS_ROOT}/.install.ini ${INSTALL_INI}
  echo "# ${INSTALL_TIME}" > ${DOWNLOADS_ROOT}/install.ini
  while IFS= read -r line; do
    var_eq_num=$(echo $line | tr -cd "=" | wc -c)
    if [ $var_eq_num -eq 1 ]; then
      line_key=$(echo $line | cut -d "=" -f1)
      line_val=$(echo $line | cut -d "=" -f2)
      line_val=$(echo ${line_val} | sed "s|\${ARCH_ALIAS_UPPER}|${ARCH_ALIAS_UPPER}|g")
      line_val=$(eval echo ${line_val} | sed "s/\\\$/\$/g")
      echo "${line_key}=${line_val}" >> ${DOWNLOADS_ROOT}/install.ini
      export ${line_key}=${line_val}
      if [ "$line_key" = REGISTRY_VERSION ]; then
        line_bashrc_num=$(grep "^export ${line_key}=${line_val}$" ~/.bashrc | wc -l || true)
        if [ $line_bashrc_num -eq 0 ]; then
          echo "export ${line_key}=${line_val}" >> ~/.bashrc
        fi
      fi
    else
      echo "${line}" >> ${DOWNLOADS_ROOT}/install.ini
    fi
  done < ${DOWNLOADS_ROOT}/.install.ini
}

# 生成离线包
DOWNLOADS_ROOT=/opt/docker-registry
DOWNLOADS_BASENAME=$(basename $DOWNLOADS_ROOT)
DOWNLOADER=curl
# 下载并安装
if $DOWNLOAD_SKIP; then
  DOWNLOADS_ROOT=${DOWNLOADS_BASENAME}
else
  rm -fr ${DOWNLOADS_ROOT}
fi
if [ "${MODE}" = PKG ]; then
  install_ini
  DOWNLOADS_FILE_REGISTRY_SH=install.sh
  DOWNLOADS_FILE_REGISTRY_IMAGES_TAR=docker/images/registry-${REGISTRY_VERSION}-${ARCH_ALIAS}.tar.gz
  download ${DOWNLOADS_ROOT}/${DOWNLOADS_FILE_REGISTRY_SH} ${INS_REGISTRY_SH}
  download ${DOWNLOADS_ROOT}/${DOWNLOADS_FILE_REGISTRY_IMAGES_TAR} ${_INS_REGISTRY_IMAGES_TAR_}
  curl -sfL $INS_DOCKER_SH | NOT_INNER_SH=false MODE=$MODE ARCH=$ARCH sh
  mv docker-install.${ARCH}.tar.gz $DOWNLOADS_ROOT
  info "生成离线包: tar -czf ${DOWNLOADS_BASENAME}.${ARCH}.tar.gz -C ${DOWNLOADS_ROOT%/*} ${DOWNLOADS_BASENAME}"
  tar -czf ${DOWNLOADS_BASENAME}.${ARCH}.tar.gz -C ${DOWNLOADS_ROOT%/*} ${DOWNLOADS_BASENAME}
  info "离线安装 - 第1步：上传离线安装包 ${DOWNLOADS_BASENAME}.${ARCH}.tar.gz"
  info "离线安装 - 第2步：解压离线安装包 tar -zxvf ${DOWNLOADS_BASENAME}.${ARCH}.tar.gz"
  info "\$ cat ${DOWNLOADS_BASENAME}/install.sh | DOWNLOAD_SKIP=true DOCKER_ROOT=/data DOCKER_IPTABLES=true sh"
elif [ -f ${REGISTRY_HOME}/docker-compose.yml ]; then
  warn "服务已存在：${REGISTRY_HOME}/docker-compose.yml"
# 安装服务
else
  install_ini
  # 安装Docker
  if which docker > /dev/null 2>&1; then
    printf "[ ${_YELLOW_}已安装${_NC_} ] $(which docker)\n"
  else
    # 离线模式
    if $DOWNLOAD_SKIP; then
      tar -zxf ${DOWNLOADS_BASENAME}/docker-install.${ARCH}.tar.gz
      cat docker-install/install.sh | NOT_INNER_SH=false DOWNLOAD_SKIP=true DOCKER_ROOT=$DOCKER_ROOT DOCKER_IPTABLES=$DOCKER_IPTABLES sh
    # 在线模式
    else
      curl -sfL $INS_DOCKER_SH | NOT_INNER_SH=false DOCKER_ROOT=$DOCKER_ROOT DOCKER_IPTABLES=$DOCKER_IPTABLES sh
    fi
  fi

  # 加载镜像
  DOWNLOADS_FILE_REGISTRY_IMAGES=docker/images/registry-${REGISTRY_VERSION}-${ARCH_ALIAS}
  download ${DOWNLOADS_ROOT}/${DOWNLOADS_FILE_REGISTRY_IMAGES}.tar.gz ${_INS_REGISTRY_IMAGES_TAR_}
  tar -zxf ${DOWNLOADS_ROOT}/${DOWNLOADS_FILE_REGISTRY_IMAGES}.tar.gz -C ${DOWNLOADS_ROOT}/docker/images
  sh ${DOWNLOADS_ROOT}/${DOWNLOADS_FILE_REGISTRY_IMAGES}/docker-load-images.sh
  
  # 启动registry
  mkdir -p ${REGISTRY_HOME}
  echo "127.0.0.1 registry.local" >> /etc/hosts
  DEFAULT_HTPASSWD=$(head -c 32 /dev/urandom | base64 | tr -dc 'a-zA-Z0-9')
  docker run --rm --entrypoint htpasswd httpd:2 -b -nBC12 ${REGISTRY_USER} ${DEFAULT_HTPASSWD} > ${REGISTRY_HOME}/auth_htpasswd
  printf "[ ${_YELLOW_}查看${_NC_} ] $ cat ${REGISTRY_HOME}/.auth_htpasswd\n"
  printf "[ ${_YELLOW_}登录${_NC_} ] $ docker login --username=${REGISTRY_USER} http://registry.local:${REGISTRY_PORT}\n"
  cat <<EOF | tee ${REGISTRY_HOME}/.auth_htpasswd >/dev/null
[registry]
Username=${REGISTRY_USER}
Secret=${DEFAULT_HTPASSWD}
registry-mirrors=["http://registry.local:${REGISTRY_PORT}"]
insecure-registries=["registry.local:${REGISTRY_PORT}"]

EOF
if [ "${REGISTRY_STORAGE}" = s3 ]; then
  read -p "STORAGE_S3_ACCESSKEY [ accesskey ] : " STORAGE_S3_ACCESSKEY < /dev/tty
  read -p "STORAGE_S3_SECRETKEY [ ****** ] : " STORAGE_S3_SECRETKEY < /dev/tty
  read -p "STORAGE_S3_REGION [ cn-north-4 ] : " STORAGE_S3_REGION < /dev/tty
  read -p "STORAGE_S3_REGIONENDPOINT [ obs.cn-north-4.myhuaweicloud.com ] : " STORAGE_S3_REGIONENDPOINT < /dev/tty
  read -p "STORAGE_S3_BUCKET [ registry-renlm-cn ] : " STORAGE_S3_BUCKET < /dev/tty
  read -p "STORAGE_S3_SECURE [ true ] : " STORAGE_S3_SECURE < /dev/tty
  read -p "STORAGE_S3_V4AUTH [ true ] : " STORAGE_S3_V4AUTH < /dev/tty
  read -p "STORAGE_S3_CHUNKSIZE [ 5242880 ] : " STORAGE_S3_CHUNKSIZE < /dev/tty
  read -p "STORAGE_S3_ROOTDIRECTORY [ /s3/object ] : " STORAGE_S3_ROOTDIRECTORY < /dev/tty
  read -p "STORAGE_TAG_CONCURRENCYLIMIT [ 8 ] : " STORAGE_TAG_CONCURRENCYLIMIT < /dev/tty
  STORAGE_S3_ACCESSKEY=${STORAGE_S3_ACCESSKEY:-"accesskey"}
  STORAGE_S3_SECRETKEY=${STORAGE_S3_SECRETKEY:-"******"}
  STORAGE_S3_REGION=${STORAGE_S3_REGION:-"cn-north-4"}
  STORAGE_S3_REGIONENDPOINT=${STORAGE_S3_REGIONENDPOINT:-"obs.cn-north-4.myhuaweicloud.com"}
  STORAGE_S3_BUCKET=${STORAGE_S3_BUCKET:-"registry-renlm-cn"}
  STORAGE_S3_SECURE=${STORAGE_S3_SECURE:-"true"}
  STORAGE_S3_V4AUTH=${STORAGE_S3_V4AUTH:-"true"}
  STORAGE_S3_CHUNKSIZE=${STORAGE_S3_CHUNKSIZE:-"5242880"}
  STORAGE_S3_ROOTDIRECTORY=${STORAGE_S3_ROOTDIRECTORY:-"/s3/object"}
  STORAGE_TAG_CONCURRENCYLIMIT=${STORAGE_TAG_CONCURRENCYLIMIT:-"8"}
  cat <<EOF | tee ${REGISTRY_HOME}/config.yml >/dev/null
version: 0.1
log:
  level: info
  fields:
    service: registry
storage:
  cache:
    blobdescriptor: inmemory
  s3:
    accesskey: ${STORAGE_S3_ACCESSKEY}
    secretkey: ${STORAGE_S3_SECRETKEY}
    region: ${STORAGE_S3_REGION}
    regionendpoint: ${STORAGE_S3_REGIONENDPOINT}
    bucket: ${STORAGE_S3_BUCKET}
    secure: ${STORAGE_S3_SECURE}
    v4auth: ${STORAGE_S3_V4AUTH}
    chunksize: ${STORAGE_S3_CHUNKSIZE}
    rootdirectory: ${STORAGE_S3_ROOTDIRECTORY}
  tag:
    concurrencylimit: ${STORAGE_TAG_CONCURRENCYLIMIT}
http:
  addr: 0.0.0.0:${REGISTRY_PORT}
  headers:
    X-Content-Type-Options:
    - nosniff
auth:
  htpasswd:
    realm: basic-realm
    path: /auth/htpasswd
health:
  storagedriver:
    enabled: true
    interval: 10s
    threshold: 3
    
EOF
  cat <<EOF | tee ${REGISTRY_HOME}/docker-compose.yml >/dev/null
services:
  registry:
    image: registry:${REGISTRY_VERSION}
    container_name: registry
    hostname: registry
    restart: always
    ports:
    - ${REGISTRY_PORT}:${REGISTRY_PORT}
    healthcheck:
      test:
      - CMD
      - wget
      - --spider
      - http://localhost:${REGISTRY_PORT}
      interval: 15s
      timeout: 3s
      retries: 4
    volumes:
    - ${REGISTRY_HOME}/auth_htpasswd:/auth/htpasswd
    - ${REGISTRY_HOME}/config.yml:/etc/distribution/config.yml
    
EOF
else
  cat <<EOF | tee ${REGISTRY_HOME}/docker-compose.yml >/dev/null
services:
  registry:
    image: registry:${REGISTRY_VERSION}
    container_name: registry
    hostname: registry
    restart: always
    ports:
    - ${REGISTRY_PORT}:${REGISTRY_PORT}
    healthcheck:
      test:
      - CMD
      - wget
      - --spider
      - http://localhost:${REGISTRY_PORT}
      interval: 15s
      timeout: 3s
      retries: 4
    environment:
      OTEL_TRACES_EXPORTER: none
      REGISTRY_LOG_LEVEL: info
      REGISTRY_HTTP_ADDR: 0.0.0.0:${REGISTRY_PORT}
      REGISTRY_AUTH: htpasswd
      REGISTRY_AUTH_HTPASSWD_PATH: /auth/htpasswd
      REGISTRY_AUTH_HTPASSWD_REALM: basic-realm
    volumes:
    - ${REGISTRY_HOME}/auth_htpasswd:/auth/htpasswd
    - ${REGISTRY_HOME}/var_lib_registry:/var/lib/registry
    
EOF
fi
{
  docker-compose -f ${REGISTRY_HOME}/docker-compose.yml up -d
}
fi

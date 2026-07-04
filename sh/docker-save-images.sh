#!/bin/sh
set -e
set -o noglob
########################################################################
### 生成离线镜像包
# $ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | PLATFORM=linux/amd64 sh -s - -i registry:3.1.1 -i httpd:2 -o registry-3.1.1
# $ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | PLATFORM=linux/arm64 sh -s - -i registry:3.1.1 -i httpd:2 -o registry-3.1.1
# $ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | PLATFORM=linux/amd64 sh -s - -i moby/buildkit:buildx-stable-1 -i nginx:1.31.2-alpine -o tools
# $ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | PLATFORM=linux/arm64 sh -s - -i moby/buildkit:buildx-stable-1 -i nginx:1.31.2-alpine -o tools
# $ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
#     sh -s - \
#     --txt https://renlm.github.io/resources/cert-manager/v1.20.2/cert-manager-images.txt \
#     --txt https://renlm.github.io/resources/istio/1.30.2/istio-images.txt \
#     --txt https://renlm.github.io/resources/rancher/2.14.2/rancher-images.txt \
#     --output rancher-images-v2.14.2
########################################################################
# $ helm repo add jetstack https://charts.jetstack.io --force-update
# $ helm fetch jetstack/cert-manager --version=v1.20.2
# $ helm repo add rancher-stable https://releases.rancher.com/server-charts/stable --force-update
# $ helm fetch rancher-stable/rancher --version=2.14.2
# $ rm -f rancher-images.txt \
#     && wget https://github.com/rancher/rancher/releases/download/v2.14.2/rancher-images.txt \
#     && sed -i '/hardened/d' rancher-images.txt \
#     && sed -i '/harvester/d' rancher-images.txt \
#     && sed -i '/neuvector/d' rancher-images.txt \
#     && sed -i '/rke2/d' rancher-images.txt \
#     && sed -i '/cilium/d' rancher-images.txt \
#     && sed -i '/longhornio/d' rancher-images.txt \
#     && sed -i '/mirrored-sig-storage/d' rancher-images.txt \
#     && sed -i '/mirrored-cloud-provider-vsphere/d' rancher-images.txt \
#     && sed -i '/rancher\/aks/d' rancher-images.txt \
#     && sed -i '/rancher\/eks/d' rancher-images.txt \
#     && sed -i '/rancher\/gke/d' rancher-images.txt \
#     && sed -i '/rancher\/scc/d' rancher-images.txt \
#     && sed -i '/rancher\/appco/d' rancher-images.txt \
#     && sed -i '/rancher\/pushprox/d' rancher-images.txt \
#     && sed -i '/rancher\/mirrored-bci/d' rancher-images.txt \
#     && sed -i '/rancher\/mirrored-messagebird-sachet/d' rancher-images.txt \
#     && sed -i '/rancher\/compliance-operator/d' rancher-images.txt \
#     && sed -i '/rancher\/mirrored-sonobuoy-sonobuoy/d' rancher-images.txt \
#     && sed -i '/rancher\/mirrored-idealista-prom2teams/d' rancher-images.txt \
#     && sed -i '/rancher\/mirrored-jimmidyson-configmap-reload/d' rancher-images.txt \
#     && sed -i '/rancher\/mirrored-jkroepke-kube-webhook-certgen/d' rancher-images.txt \
#     && sed -i '/rancher\/supportability-review/d' rancher-images.txt \
#     && sed -i '/rancher\/mirrored-calico/d' rancher-images.txt \
#     && sed -i '/rancher\/rancher-csp-adapter/d' rancher-images.txt \
#     && sed -i '/rancher\/ui-plugin-catalog/d' rancher-images.txt \
#     && sed -i '/prometheus/d' rancher-images.txt \
#     && sed -i '/grafana/d' rancher-images.txt \
#     && sed -i '/elemental/d' rancher-images.txt \
#     && sed -i '/nginx/d' rancher-images.txt \
#     && sed -i '/-k3s/{/v1.34.8-k3s1/!d}' rancher-images.txt
########################################################################
DOCKER_LOAD_IMAGES_SH="https://renlm.github.io/sh/docker-load-images.sh"
DOWNLOADER_URL=${DOWNLOADER_URL:-"https://oss.renlm.cn"}
PLATFORM=${PLATFORM:-"linux/amd64,linux/arm64"}
OUTPUT=docker-save-images
IMAGES_ARR=""
TXT_ARR=""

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

  # Disable exit-on-error so we can do custom error messages on failure
  set +e

  # Default to a failure status
  status=1

  case $DOWNLOADER in
    curl)
      printf "[ ${_GREEN_}下载${_NC_} ] curl -o $1 -sfL $2\n"
      curl -o $1 -sfL $2
      status=$?
    ;;
    wget)
      printf "[ ${_GREEN_}下载${_NC_} ] wget -qO $1 $2\n"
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
}

# 参数校验
if [ "$PLATFORM" = "linux/amd64" ] || [ "$PLATFORM" = "linux/arm64" ] || [ "$PLATFORM" = "linux/amd64,linux/arm64" ] || [ "$PLATFORM" = "linux/arm64,linux/amd64" ]; then
  info "PLATFORM: $PLATFORM"
else
  fatal "Unknown PLATFORM: $PLATFORM, linux/amd64 or linux/arm64 or linux/amd64,linux/arm64"
  exit 1
fi

# ossutil
DOWNLOADER=curl
if ! which ossutil > /dev/null 2>&1; then
  if uname -m | grep -q aarch64; then
    download /usr/local/bin/ossutil ${DOWNLOADER_URL}/ossutil/arm64/ossutil
  else
    download /usr/local/bin/ossutil ${DOWNLOADER_URL}/ossutil/amd64/ossutil
  fi
  {
    chmod +x /usr/local/bin/ossutil
  }
fi
# ossutil cp registry-3.1.1-amd64.tar.gz oss://renlm-github-io/docker/images/
# ossutil cp registry-3.1.1-arm64.tar.gz oss://renlm-github-io/docker/images/
# ossutil cp tools-amd64.tar.gz oss://renlm-github-io/docker/images/
# ossutil cp tools-arm64.tar.gz oss://renlm-github-io/docker/images/
# ossutil cp rancher-images-v2.14.2.tar.gz oss://renlm-github-io/docker/images/
if [ ! -f ~/.ossutilconfig ]; then
  cat <<EOF | tee ~/.ossutilconfig >/dev/null
[Credentials]
language=EN
accessKeyID={ak}
accessKeySecret={sk}
endpoint=oss-cn-beijing.aliyuncs.com
EOF
fi

help=false
usage() {
  info "USAGE: $0 [--txt rancher-images.txt] [--images registry:3.1.1] [--output rancher-images.tar]"
  info "  [-t|--txt url] txt file with list of images; one image per line."
  info "  [-i|--images image] docker image full name."
  info "  [-o|--output fileName] tar generated by docker save."
  info "  [-h|--help] Usage message"
}

while [ $# -gt 0 ]; do
  key="$1"
  case $key in
    -t|--txt)
    TXT_ARR="$TXT_ARR $2"
    shift # past argument
    shift # past value
    ;;
    -i|--images)
    IMAGES_ARR="$IMAGES_ARR $2"
    shift # past argument
    shift # past value
    ;;
    -o|--output)
    OUTPUT=$2
    shift # past argument
    shift # past value
    ;;
    -h|--help)
    help=true
    shift
    ;;
    *)
    usage
    exit 1
    ;;
  esac
done

if $help; then
  usage
  exit 0
fi

# 下载镜像
DOWNLOADS_ROOT=/opt/${OUTPUT}
PLATFORM_NUM=$(( $(echo ${PLATFORM} | tr -cd ',' | wc -c) + 1 ))
if [ $PLATFORM_NUM -eq 1 ]; then
  DOWNLOADS_ROOT="/opt/${OUTPUT}-${PLATFORM##*/}"
fi
mkdir -p ${DOWNLOADS_ROOT}
DOWNLOADS_BASENAME=$(basename $DOWNLOADS_ROOT)
IMAGES_TXT=${DOWNLOADS_BASENAME}.txt
if [ ! -f ${DOWNLOADS_ROOT}/${IMAGES_TXT} ]; then
  echo "@PLATFORM=${PLATFORM}" > ${DOWNLOADS_ROOT}/${IMAGES_TXT}
fi
docker_pull() {
  pullImage="$@"
  if [ ! -z "${pullImage}" ]; then
    for i in $(seq 1 $PLATFORM_NUM); do
      targetImage="${pullImage}"
      PLATFORM_ITEM=$(echo "$PLATFORM" | cut -d ',' -f $i)
      if [ $PLATFORM_NUM -gt 1 ]; then
        targetImage="${targetImage}-${PLATFORM_ITEM##*/}"
      fi
      targetBasename=$(basename $targetImage)
      targetBasename=$(echo ${targetBasename} | sed "s/:/-/g")
      IMAGES_TXT_LINE="${pullImage}=${PLATFORM_ITEM}@${targetBasename}.tar@${targetImage}"
      IMAGES_TXT_LINE_NUM=$(cat ${DOWNLOADS_ROOT}/${IMAGES_TXT} | grep "${IMAGES_TXT_LINE}" | wc -l || true)
      if [ $IMAGES_TXT_LINE_NUM -eq 1 ]; then
        info "Image saved: ${targetImage}"
        continue
      fi
      if docker pull --platform ${PLATFORM_ITEM} ${pullImage} > /dev/null 2>&1; then
        if [ $PLATFORM_NUM -gt 1 ]; then
          if docker tag ${pullImage} ${targetImage} > /dev/null 2>&1; then
            info "Image saving: ${targetImage}"
            docker save --platform ${PLATFORM_ITEM} -o ${DOWNLOADS_ROOT}/${targetBasename}.tar ${targetImage}
            docker rmi ${targetImage} --force > /dev/null 2>&1 || true
            docker rmi ${pullImage} --force > /dev/null 2>&1 || true
            echo "${IMAGES_TXT_LINE}" >> ${DOWNLOADS_ROOT}/${IMAGES_TXT}
          else
            fatal "Image tag failed: ${targetImage}"
          fi
        else
          info "Image saving: ${targetImage}"
          docker save --platform ${PLATFORM_ITEM} -o ${DOWNLOADS_ROOT}/${targetBasename}.tar ${targetImage}
          docker rmi ${targetImage} --force > /dev/null 2>&1 || true
          echo "${IMAGES_TXT_LINE}" >> ${DOWNLOADS_ROOT}/${IMAGES_TXT}
        fi
      else
        fatal "Image pull failed: ${pullImage}"
      fi
    done
  fi
}
for image in $IMAGES_ARR; do
  docker_pull $image
done
for txt in $TXT_ARR; do
  txt_file=${txt##*/}
  download $txt_file $txt
  sed -i '/^#/d' $txt_file
  while IFS= read -r line; do
    docker_pull $line
  done < $txt_file
done

download ${DOWNLOADS_ROOT}/docker-load-images.sh ${DOCKER_LOAD_IMAGES_SH}
IMAGES_NUM=$(grep -v "^@PLATFORM=" ${DOWNLOADS_ROOT}/${IMAGES_TXT} | wc -l)
info "Creating ${DOWNLOADS_BASENAME}.tar.gz with $IMAGES_NUM images"
tar -czf ${DOWNLOADS_BASENAME}.tar.gz -C ${DOWNLOADS_ROOT%/*} ${DOWNLOADS_BASENAME}
info "上传离线镜像包 ${DOWNLOADS_BASENAME}.tar.gz"
info "解压离线镜像包 tar -zxvf ${DOWNLOADS_BASENAME}.tar.gz"
info "场景1 - 加载离线镜像包到本地 sh ${DOWNLOADS_BASENAME}/docker-load-images.sh"
info "场景2 - 推送到远程私有仓库 TAG_ENABLE=true INSECURE_REGISTRY=true TAG_REGISTRY=registry.local:5000 sh ${DOWNLOADS_BASENAME}/docker-load-images.sh"

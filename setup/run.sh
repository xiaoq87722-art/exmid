#!/bin/bash

# 颜色定义
YELLOW="\e[33m"
GREEN="\e[32m"
RED="\e[31m"
RESET="\e[0m"

# Ubuntu 默认值参考
DEFAULT_NOFILE=1024
DEFAULT_NPROC=4096

# 检查 ulimit 当前值
check_ulimit() {
    current_nofile=$(ulimit -n)
    current_nproc=$(ulimit -u)

    if [[ "$current_nofile" -eq "$DEFAULT_NOFILE" ]]; then
        echo -e "${YELLOW}nofile 当前值为 $current_nofile，可能是 Ubuntu 默认限制，建议优化。${RESET}"
    else
        echo -e "${GREEN}nofile 当前值为 $current_nofile${RESET}"
    fi

    if [[ "$current_nproc" -eq "$DEFAULT_NPROC" ]]; then
        echo -e "${YELLOW}nproc 当前值为 $current_nproc，可能是 Ubuntu 默认限制，建议优化。${RESET}"
    else
        echo -e "${GREEN}nproc 当前值为 $current_nproc${RESET}"
    fi
}

# 检查目录是否存在
check_docker_dir() {
    if [[ ! -d /root/docker ]]; then
        echo -e "${RED}错误：/root/docker 目录不存在，请先创建该目录或检查路径。${RESET}"
        exit 1
    fi
}

# 遍历 /root/docker 中的目录并启动容器
check_and_start_containers() {
    echo -e "${GREEN}检查 /root/docker 中的 docker-compose 项目...${RESET}"

    for dir in /root/docker/*/; do
        compose_file="${dir}docker-compose.yml"
        if [[ -f "$compose_file" ]]; then
            container_name=$(basename "$dir")
            echo -e "${GREEN}检测到 Compose 文件: ${compose_file}${RESET}"
            echo -en "${GREEN}是否启动容器：${container_name}？(y/n): ${RESET}"
            read answer
            if [[ $answer == [Yy] ]]; then
                echo -e "${GREEN}正在启动容器：${container_name}${RESET}"
                (
                    cd "$dir" && docker compose up -d
                )
            else
                echo -e "${YELLOW}已跳过容器：${container_name}${RESET}"
            fi
        fi
    done
}

# 主流程
check_ulimit
check_docker_dir
check_and_start_containers

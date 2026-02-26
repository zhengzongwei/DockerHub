# 使用 ARG 指令来接收环境变量，并提供默认值
ARG GITEA_VERSION=1.25.4-rootless

# 使用动态版本的基础镜像
FROM gitea/gitea:${GITEA_VERSION}

LABEL maintainer="zhengzongwei<zhengzongwei@foxmail.com>"
LABEL description="Customized Gitea Docker image with additional packages"

# 切换到 root 用户进行系统级安装
USER root

# 更新软件源为清华镜像
RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apk/repositories

# 更新 apk 缓存
RUN apk update --no-cache && apk upgrade --no-cache

# 安装文档渲染所需的软件包
RUN apk --no-cache add \
    asciidoctor \
    freetype \
    freetype-dev \
    gcc \
    g++ \
    git \
    libpng \
    libffi-dev \
    openssh-client \
    pandoc \
    python3-dev \
    py3-pyzmq \
    curl \
    ca-certificates \
    pipx \
    py3-pip

# 清理缓存以减小镜像大小
RUN rm -rf /var/cache/apk/*

# 使用 pip 安装 Python 工具到系统目录，然后为 git 用户创建符号链接
RUN pip install --no-cache-dir --break-system-packages jupyter docutils -i https://pypi.tuna.tsinghua.edu.cn/simple

# 切换回 git 用户（rootless 镜像的默认用户）
USER git

# 将系统安装的 jupyter 链接到用户目录
RUN mkdir -p /home/git/.local/bin && \
    ln -sf /usr/bin/jupyter /home/git/.local/bin/jupyter && \
    ln -sf /usr/bin/rst* /home/git/.local/bin/ 2>/dev/null || true

# 确保 pip 路径在 PATH 中
ENV PATH="/home/git/.local/bin:/usr/bin:$PATH"

# 验证安装
RUN asciidoctor --version && \
    pandoc --version && \
    python3 --version && \
    jupyter --version

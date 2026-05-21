FROM docker.io/nvidia/cuda:12.8.0-devel-ubuntu22.04
LABEL maintainer="gkarthik <gkarthik@scripps.edu>"

ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /root/

RUN apt-get update -qq && \
    apt-get install -qq -y --no-install-recommends \
        wget ca-certificates build-essential autoconf automake libtool \
        git pkg-config cmake openjdk-17-jdk && \
    rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64

RUN git clone --depth=1 --branch v4.0.1 https://github.com/beagle-dev/beagle-lib.git && \
    cd beagle-lib && \
    mkdir build && cd build && \
    cmake -DCMAKE_INSTALL_PREFIX=/usr/local -DBUILD_OPENCL=OFF -DBUILD_CUDA=ON .. && \
    make -j"$(nproc)" && \
    make install && \
    ldconfig

ENV LD_LIBRARY_PATH=/usr/local/lib:${LD_LIBRARY_PATH}
ENV JAVA_TOOL_OPTIONS=-Dfile.encoding=UTF8

RUN wget -q https://github.com/beast-dev/beast-mcmc/releases/download/v10.5.0/BEAST_X_v10.5.0.tgz && \
    tar xf BEAST_X_v10.5.0.tgz && \
    cp -r BEASTv10.5.0/bin/* /usr/local/bin/ && \
    cp -r BEASTv10.5.0/lib/* /usr/local/lib/ && \
    chmod a+rx /usr/local/bin/beast /usr/local/bin/beauti /usr/local/bin/loganalyser \
               /usr/local/bin/logcombiner /usr/local/bin/treeannotator /usr/local/bin/treestat && \
    chmod a+r /usr/local/lib/beast.jar /usr/local/lib/beauti.jar && \
    rm -rf BEAST_X_v10.5.0.tgz BEASTv10.5.0

RUN mkdir -p /opt/beast-beagle-docker
COPY --chmod=0755 run.sh /opt/beast-beagle-docker/run.sh

RUN groupadd --gid 1000 beast && \
    useradd --uid 1000 --gid 1000 --create-home --shell /bin/bash beast && \
    mkdir -p /data && \
    chmod 1777 /data

WORKDIR /data/
USER beast
ENTRYPOINT ["/opt/beast-beagle-docker/run.sh"]

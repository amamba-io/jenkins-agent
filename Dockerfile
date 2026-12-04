FROM --platform=linux/amd64 ubuntu:24.04 as build
RUN sed -i 's|http://archive.ubuntu.com|http://mirrors.aliyun.com|g' /etc/apt/sources.list.d/ubuntu.sources \
    && sed -i 's|http://security.ubuntu.com|http://mirrors.aliyun.com|g' /etc/apt/sources.list.d/ubuntu.sources
RUN apt-get update -y && apt-get --no-install-recommends install curl wget openjdk-11-jre-headless ca-certificates maven bzip2 -y
RUN curl -fL --retry 3 --retry-delay 5 --connect-timeout 10 -o /tmp/jcli-linux-amd64.tar.gz https://github.com/jenkins-zh/jenkins-cli/releases/latest/download/jcli-linux-amd64.tar.gz
RUN tar -xzf /tmp/jcli-linux-amd64.tar.gz -C /usr/local/bin
RUN curl -fL --retry 3 --retry-delay 5 --connect-timeout 10 -o /tmp/phantomjs-2.1.1-linux-x86_64.tar.bz2 https://bitbucket.org/ariya/phantomjs/downloads/phantomjs-2.1.1-linux-x86_64.tar.bz2
RUN tar -jxf /tmp/phantomjs-2.1.1-linux-x86_64.tar.bz2 -C /tmp
RUN mv /tmp/phantomjs-2.1.1-linux-x86_64/bin/phantomjs /usr/local/bin
COPY formula.yaml /
COPY remove-bundle-plugins.groovy /
COPY hack/download_auth_plugin_hpi.sh hack/download_auth_plugin_hpi.sh
COPY version.yaml /
RUN chmod +x hack/download_auth_plugin_hpi.sh
WORKDIR /
RUN jcli cwp --install-artifacts --config-path formula.yaml --batch-mode --show-progress
# must after at `jcli cwp` avoid overwrite
RUN ./hack/download_auth_plugin_hpi.sh -v

# The official Alpine variant includes the OpenSSH and OpenSSL security backports.
FROM jenkins/jenkins:2.580.3-alpine-jdk21
COPY --from=build /tmp/output/target/jenkins-1.0-SNAPSHOT.war /usr/share/jenkins/jenkins.war
COPY --from=build /tmp/daocloud-oic-auth.hpi /usr/share/jenkins/ref/plugins/daocloud-oic-auth.hpi
ENV JAVA_OPTS -Djenkins.install.runSetupWizard=false
ENTRYPOINT ["tini", "--", "/usr/local/bin/jenkins.sh"]

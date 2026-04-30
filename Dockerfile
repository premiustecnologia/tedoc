FROM registry.access.redhat.com/ubi8/openjdk-8:1.10-1 AS builder

ARG SIGA_VERSAO=develop

USER root

COPY . /tedoc/
WORKDIR /tedoc
RUN mvn clean package -Dmaven.test.skip -Dsiga.versao=${SIGA_VERSAO} -s settings.xml

FROM docker.io/daggerok/jboss-eap-7.2:7.2.5-alpine
LABEL org.opencontainers.image.authors="wendell.lira@premiustecnologia.com.br"

USER root

# Bibliotecas adicionais necessárias no container
RUN sudo apk --update --no-cache add busybox-extras graphviz fontconfig ttf-freefont ttf-dejavu
RUN fc-cache -f
RUN ln -s /usr/lib/libfontconfig.so.1 /usr/lib/libfontconfig.so && \
    ln -s /lib/libuuid.so.1 /usr/lib/libuuid.so.1 && \
    ln -s /lib/libc.musl-x86_64.so.1 /usr/lib/libc.musl-x86_64.so.1
ENV LD_LIBRARY_PATH /usr/lib
RUN chmod -R 777 ${JBOSS_HOME}

USER ${JBOSS_USER}

# Diretório-base de armazenamento de arquivos da aplicação
ENV TEDOC_HOME /home/jboss/tedoc
RUN mkdir -p ${TEDOC_HOME}
RUN chmod -R 777 ${TEDOC_HOME}

# Outros serviços que executam no JBoss
ENV DEPLOYMENTS_HOME ${JBOSS_HOME}/standalone/deployments
# https://api.github.com/repos/projeto-siga/siga-docker/releases/latest
RUN wget https://github.com/projeto-siga/siga-docker/releases/download/v1.1/ckeditor.war -O ${DEPLOYMENTS_HOME}/ckeditor.war 
# https://api.github.com/repos/assijus/blucservice/releases/latest
RUN wget https://github.com/assijus/blucservice/releases/download/v2.3.6/blucservice.war -O ${DEPLOYMENTS_HOME}/blucservice.war
# https://api.github.com/repos/projeto-siga/vizservice/releases/latest
RUN wget https://github.com/projeto-siga/vizservice/releases/download/v1.0.0.0/vizservice.war -O ${DEPLOYMENTS_HOME}/vizservice.war
# https://api.github.com/repos/assijus/assijus/releases/latest
RUN wget https://github.com/assijus/assijus/releases/download/v4.1.4/assijus.war -O ${DEPLOYMENTS_HOME}/assijus.war

# Driver JDBC do MySQL
ENV JDBC_DRIVER_FILENAME 'mysql-connector-j-8.0.33.jar'
RUN mkdir -p ${JBOSS_HOME}/modules/com/mysql/main
RUN wget https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.0.33/${JDBC_DRIVER_FILENAME} -O ${JBOSS_HOME}/modules/com/mysql/main/${JDBC_DRIVER_FILENAME}
RUN touch ${JBOSS_HOME}/modules/com/mysql/main/module.xml
RUN echo "<?xml version=\"1.0\" ?><module xmlns=\"urn:jboss:module:1.1\" name=\"com.mysql\"><resources><resource-root path=\"${JDBC_DRIVER_FILENAME}\"/></resources><dependencies><module name=\"javax.api\"/><module name=\"javax.transaction.api\"/></dependencies></module>" \
  > ${JBOSS_HOME}/modules/com/mysql/main/module.xml



COPY --from=builder /tedoc/target/*.war $DEPLOYMENTS_HOME/
RUN mv ${JBOSS_HOME}/standalone/configuration/standalone.xml ${TEDOC_HOME}/standalone.xml.original
COPY /docker/standalone.xml ${TEDOC_HOME}

# OPENSHIFT (config maps do standalone.xml com volume montado em $TEDOC_SCRIPTS_HOME)
RUN ln -s ${TEDOC_HOME}/standalone.xml ${JBOSS_HOME}/standalone/configuration/standalone.xml

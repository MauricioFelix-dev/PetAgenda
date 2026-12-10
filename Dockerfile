# Imagem usada pelo Vercel (Container Runtime) para publicar o PetAgenda.
# Etapa 1: compila o projeto com Maven e gera o .jar
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -q -B dependency:go-offline
COPY src src
RUN mvn -q -B -DskipTests package

# Etapa 2: imagem final, só com o Java e o .jar
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/target/api-0.0.1-SNAPSHOT.jar app.jar
# O Vercel envia as requisições para a porta definida em PORT (padrão 80).
# O endereço, o usuário e a senha do banco vêm das variáveis de ambiente
# SPRING_DATASOURCE_URL, SPRING_DATASOURCE_USERNAME e SPRING_DATASOURCE_PASSWORD.
ENV PORT=80
EXPOSE 80
CMD ["sh", "-c", "exec java -XX:MaxRAMPercentage=75 -jar app.jar --server.port=${PORT}"]

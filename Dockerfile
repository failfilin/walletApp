FROM --platform=$BUILDPLATFORM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /build
COPY pom.xml ./
COPY src ./src
RUN mvn -B -ntp verify \
    && cp target/personal-finance-*.jar /app.jar

FROM eclipse-temurin:17-jre-noble AS runtime

COPY --from=build /app.jar /app/app.jar
WORKDIR /data
RUN mkdir .finance-data \
    && chown 10001:10001 /data /data/.finance-data

USER 10001:10001
ENTRYPOINT ["java", "-jar", "/app/app.jar"]

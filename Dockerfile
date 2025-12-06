FROM gradle:8.5-jdk19 AS build

WORKDIR /app

COPY build.gradle settings.gradle ./
COPY src ./src
COPY public ./public

RUN gradle build -x test --no-daemon

FROM eclipse-temurin:19-jre

WORKDIR /app

COPY --from=build /app/build/libs/*.jar ./app.jar
COPY --from=build /app/public ./public
COPY trading_settings.json ./trading_settings.json

ENV PORT=5000
EXPOSE 5000

CMD ["java", "-cp", "app.jar", "com.spiketrade.web.WebMain"]

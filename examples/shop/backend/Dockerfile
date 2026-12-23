FROM dart:stable AS build
WORKDIR /app
COPY pubspec.* ./
RUN dart pub get
COPY . .
RUN dart compile exe bin/service.dart -o /app/service && \
    dart compile exe bin/monolith.dart -o /app/monolith

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/service /app/monolith /app/
ENTRYPOINT ["/app/service"]

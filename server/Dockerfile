# syntax=docker/dockerfile:1

FROM dart:3.14.0 AS build

WORKDIR /workspace

COPY server/docker/workspace_pubspec.yaml pubspec.yaml
COPY pubspec.lock pubspec.lock

COPY packages/core/pubspec.yaml packages/core/
COPY packages/blocks/tasks/pubspec.yaml packages/blocks/tasks/
COPY packages/blocks/milestones/pubspec.yaml packages/blocks/milestones/
COPY packages/blocks/journal/pubspec.yaml packages/blocks/journal/
COPY packages/blocks/links/pubspec.yaml packages/blocks/links/
COPY packages/sync/pubspec.yaml packages/sync/
COPY packages/client/pubspec.yaml packages/client/
COPY packages/actions/pubspec.yaml packages/actions/
COPY tools/mcp/pubspec.yaml tools/mcp/
COPY server/pubspec.yaml server/
RUN dart pub get --directory=server

COPY packages packages
COPY tools/mcp tools/mcp
COPY server server
RUN dart compile exe server/bin/server.dart -o /workspace/kokonotsu-server

FROM scratch

COPY --from=build /runtime/ /
COPY --from=build /usr/share/zoneinfo /usr/share/zoneinfo
COPY --from=build /workspace/kokonotsu-server /app/kokonotsu-server

ENV KOKONOTSU_HOST=0.0.0.0
ENV KOKONOTSU_PORT=8080
EXPOSE 8080

CMD ["/app/kokonotsu-server"]

FROM alpine:3.25

RUN apk update
RUN apk add --no-cache  u-boot-tools alpine-sdk
RUN adduser -D -G abuild abuild


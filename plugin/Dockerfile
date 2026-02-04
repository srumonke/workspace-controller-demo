FROM alpine:3.19

RUN apk add --no-cache bash curl jq grep sed

COPY plugin/list_workspaces.sh /usr/local/bin/list_workspaces.sh
RUN chmod +x /usr/local/bin/list_workspaces.sh

ENTRYPOINT ["/usr/local/bin/list_workspaces.sh"]

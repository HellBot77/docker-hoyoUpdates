FROM alpine/git AS base

ARG TAG=latest
RUN git clone https://github.com/Escartem/hoyoUpdates.git && \
    cd hoyoUpdates && \
    ([[ "$TAG" = "latest" ]] || git checkout ${TAG}) && \
    rm -rf .git

FROM node:alpine AS build

WORKDIR /hoyoUpdates
COPY --from=base /git/hoyoUpdates .
RUN npm ci && \
    npm run build && \
    rm -rf node_modules && \
    npm ci --omit=dev

FROM node:alpine

WORKDIR /hoyoUpdates
COPY --from=build /hoyoUpdates/package.json ./
COPY --from=build /hoyoUpdates/node_modules ./node_modules
COPY --from=build /hoyoUpdates/.next ./.next

EXPOSE 3000
ENV NODE_ENV=production
CMD [ "npm", "start" ]

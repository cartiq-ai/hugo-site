#####################################################################
#                            Build Stage                              #
#####################################################################
FROM node:18-alpine AS node-builder
# Install dependencies
WORKDIR /app
COPY package*.json ./
RUN npm install

# Copy source files
COPY . .

FROM hugomods/hugo:exts-0.134.0 as hugo-builder
# Copy node_modules from node build stage
COPY --from=node-builder /app/node_modules /src/node_modules
# Copy the rest of the source
COPY . /src
# Build site
RUN hugo --minify --enableGitInfo

#####################################################################
#                            Final Stage                              #
#####################################################################
FROM hugomods/hugo:nginx
# Copy the generated files to keep the image as small as possible.
COPY --from=hugo-builder /src/public /site
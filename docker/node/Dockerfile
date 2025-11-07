ARG NODE_VERSION

FROM node:${NODE_VERSION}-bullseye AS base

# Рабочая директория
WORKDIR /var/project

# Устанавливаем Yarn (если не встроен)
# RUN npm install -g yarn

# Create and change user
ARG UID=1000
ARG GID=1000
ARG user=node

# Create system user to run Composer and Artisan Commands
# RUN useradd -G www-data,root -u $UID -d /home/$user $user
#RUN mkdir -p /home/$user/.composer && \
#    chown -R $user:$user /home/$user

# working dir and ownership
#RUN chown -R $user:$user /var/project

#USER $user
# End create and change user

# Устанавливаем зависимости
FROM base AS deps

COPY ./package.json ./yarn.lock* ./
RUN yarn install --frozen-lockfile

# Dev environment
FROM base AS develop
COPY --from=deps /var/project/node_modules ./node_modules
COPY ./ ./
CMD ["yarn", "dev", "--host"]

# Production build
FROM base AS production
COPY --from=deps /var/project/node_modules ./node_modules
COPY ./ ./
RUN yarn build

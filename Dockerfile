FROM ruby:3.3
RUN apt-get update && apt-get install -y build-essential git nodejs && rm -rf /var/lib/apt/lists/*
WORKDIR /srv/jekyll
COPY Gemfile* ./
RUN bundle install

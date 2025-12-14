#!/bin/bash
DIR=$(cd `dirname $0`;pwd)
docker run --rm -v $DIR:/certs \
  -e SSL_SUBJECT=www.maleilearn.com   paulczar/omgwtfssl

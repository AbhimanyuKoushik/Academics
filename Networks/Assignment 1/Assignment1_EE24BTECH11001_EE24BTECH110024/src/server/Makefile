APP = Server
SRCS = runServer.cpp ../../inc/socket.hpp ../../inc/server.hpp

CC = g++
CFLAGS = -Wall -O2 -std=c++20 ${shell pkg-config --cflags openssl}
LDFLAGS = ${shell pkg-config --libs openssl}

build/${APP} : ${SRCS} | build
	${CC} ${CFLAGS} -o $@ ${SRCS} ${LDFLAGS}

build:
	@mkdir -p $@
	cp ../../certs/server.key ../../certs/server.pem  $@/

clean:
	rm -rf build/

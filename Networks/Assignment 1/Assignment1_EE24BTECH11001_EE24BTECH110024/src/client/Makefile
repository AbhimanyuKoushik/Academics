APP = Client
SRCS = runClient.cpp ../../inc/socket.hpp ../../inc/transport.hpp ../../inc/client.hpp

CC = g++
CFLAGS = -Wall -O2 ${shell pkg-config --cflags openssl} 
LDFLAGS = ${shell pkg-config --libs openssl}

build/${APP} : ${SRCS} | build
	${CC} ${CFLAGS} -o $@ ${SRCS} ${LDFLAGS}

build:
	@mkdir -p $@
	cp  ../../certs/ca.pem  $@/

clean:
	rm -rf build/


#pragma once

#include <arpa/inet.h>
#include <netdb.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <unistd.h>

#include <cstring>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <thread>
#include <tuple>
#include <utility>

#include "socket.hpp"
#include "transport.hpp"

class Server {
 private:
  uint16_t serverPort;
  Socket serverSocket;
  int addrFamily;
  static constexpr uint32_t msgBacklog = 10;
  std::unique_ptr<ITransport> transportType;

  void* getAddr(struct sockaddr* sa) {
    if (sa->sa_family == AF_INET) {
      return &reinterpret_cast<struct sockaddr_in*>(sa)->sin_addr;
    } else {
      return &reinterpret_cast<struct sockaddr_in6*>(sa)->sin6_addr;
    }
  }

  void handleClient(Socket clientSocket, std::string clientIP) {
    try {
      auto transport = transportType->clone();
      transport->handshake(clientSocket.get(), clientIP);

      for (;;) {
        std::string rcvMsg = transport->receive();
        if (rcvMsg.empty()) {
          std::cout << "Client disconnected: " << clientIP << "\n";
          break;
        }

        std::cout << "Received (from " << clientIP << "): " << rcvMsg << "\n";
        transport->send(rcvMsg);
      }
    } catch (const std::exception& e) {
      std::cerr << "Client error (" << clientIP << "): " << e.what() << "\n";
    }
  }

 public:
  Server(uint16_t port, int protocol, std::unique_ptr<ITransport> transportType)
      : serverPort{port},
        addrFamily{protocol},
        transportType(std::move(transportType)) {
    if (!(protocol == AF_INET || protocol == AF_INET6)) {
      throw std::invalid_argument(
          "Error: Protocol must be AF_INET or AF_INET6.");
    }

    struct addrinfo hints{}, *servinfo;
    hints.ai_family = addrFamily;
    hints.ai_socktype = SOCK_STREAM;
    hints.ai_flags = AI_PASSIVE;

    if (getaddrinfo(nullptr, std::to_string(serverPort).c_str(), &hints,
                    &servinfo) != 0) {
      throw std::runtime_error("getaddrinfo failed");
    }

    std::unique_ptr<struct addrinfo, decltype(&freeaddrinfo)> addrInfoGuard(
        servinfo, &freeaddrinfo);

    serverSocket = Socket(socket(servinfo->ai_family, servinfo->ai_socktype,
                                 servinfo->ai_protocol));

    if (!serverSocket.isValid()) {
      throw std::runtime_error("server socket creation failed");
    }

    int check{1};
    if (setsockopt(serverSocket.get(), SOL_SOCKET, SO_REUSEADDR, &check,
                   sizeof(int)) < 0) {
      throw std::runtime_error("setsockopt failed");
    }

    if (bind(serverSocket.get(), servinfo->ai_addr, servinfo->ai_addrlen) < 0) {
      throw std::runtime_error("bind failed");
    }

    if (listen(serverSocket.get(), msgBacklog) < 0) {
      throw std::runtime_error("listen failed");
    }
  }

  void run() {
    struct sockaddr_storage clientAddr;
    char clientIP[INET6_ADDRSTRLEN];

    for (;;) {
      socklen_t addrSize = sizeof(clientAddr);
      Socket clientSocket(
          accept(serverSocket.get(),
                 reinterpret_cast<struct sockaddr*>(&clientAddr), &addrSize));

      if (!clientSocket.isValid()) {
        perror("accept");
        continue;
      }

      inet_ntop(addrFamily,
                getAddr(reinterpret_cast<struct sockaddr*>(&clientAddr)),
                clientIP, sizeof(clientIP));

      std::cout << "Connection from: " << clientIP << "\n";

      std::jthread clientHandler(&Server::handleClient, this,
                                 std::move(clientSocket),
                                 std::string(clientIP));
      clientHandler.detach();
    }
  }
};

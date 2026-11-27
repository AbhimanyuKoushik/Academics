#pragma once

#include <arpa/inet.h>
#include <net/if.h>
#include <netdb.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <unistd.h>

#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

#include "socket.hpp"
#include "transport.hpp"

class Client {
  std::string domain;
  uint16_t port;
  int addrFamily;
  Socket socketFd;
  std::unique_ptr<ITransport> transport;
  std::string interface;

 public:
  Client(std::string domain, uint16_t port, std::unique_ptr<ITransport> trans,
         int protocol = AF_INET, std::string interface = "%wlp0s20f0u5")
      : domain(std::move(domain)),
        port(port),
        addrFamily(protocol),
        transport(std::move(trans)),
        interface(interface) {
    if (protocol != AF_INET && protocol != AF_INET6) {
      throw std::invalid_argument("Protocol must be AF_INET or AF_INET6");
    }
  }

  void connect() {
    struct addrinfo hints{}, *servinfo;
    hints.ai_family = addrFamily;
    hints.ai_socktype = SOCK_STREAM;

    if (getaddrinfo(domain.c_str(), std::to_string(port).c_str(), &hints,
                    &servinfo) != 0) {
      throw std::runtime_error("getaddrinfo failed");
    }
    std::unique_ptr<struct addrinfo, decltype(&freeaddrinfo)> addrGuard(
        servinfo, &freeaddrinfo);

    socketFd = Socket(socket(servinfo->ai_family, servinfo->ai_socktype,
                             servinfo->ai_protocol));
    if (!socketFd.isValid()) {
      throw std::runtime_error("Socket creation failed");
    }
    if (servinfo->ai_family == AF_INET6) {
      auto* addr6 = reinterpret_cast<sockaddr_in6*>(servinfo->ai_addr);

      addr6->sin6_scope_id = if_nametoindex("wlp0s20f0u5");

      if (addr6->sin6_scope_id == 0) {
        throw std::system_error(errno, std::generic_category(),
                                "if_nametoindex failed");
      }
    }

    if (::connect(socketFd.get(), servinfo->ai_addr, servinfo->ai_addrlen) ==
        -1) {
      throw std::system_error(errno, std::generic_category(), "connect failed");
    }

    transport->handshake(socketFd.get(), domain);
  }

  void send(const std::string& msg) { transport->send(msg); }

  std::string receive(size_t maxLen = 1024) {
    return transport->receive(maxLen);
  }
};

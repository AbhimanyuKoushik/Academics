#pragma once

#include <arpa/inet.h>
#include <netdb.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <unistd.h>

#include <cstring>
#include <iostream>
#include <string>

#include "EndSystem.hpp"

class EchoClient : public EndSystem {
 protected:
  struct addrinfo hints_;

 public:
  EchoClient();
  void setHints(struct addrinfo hints);
  bool connectToServer(std::string hostname, std::string port);

  void startSystem() override;
  void closeSystem() override;
};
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

constexpr int MAX_PENDING_REQS = 5;

class EchoServer : public EndSystem {
 private:
  void serveClient(int clientSocketFD);

 public:
  bool setupSystem(std::string port);
  void startSystem() override;
  void closeSystem() override;
};
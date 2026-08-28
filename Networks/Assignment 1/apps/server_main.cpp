#include <iostream>

#include "EchoServer.hpp"

int main(int argc, char** argv) {
  if (argc != 2) {
    std::cerr << "Usage: " << argv[0] << " [Port]\n";
    exit(EXIT_FAILURE);
  }

  std::string portnumber = argv[1];

  EchoServer* serverInst = new EchoServer();

  if (serverInst->setupSystem(portnumber)) {
    serverInst->startSystem();
  }

  serverInst->closeSystem();
  delete serverInst;
}
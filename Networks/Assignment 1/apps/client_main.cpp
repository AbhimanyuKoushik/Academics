#include <iostream>

#include "EchoClient.hpp"

int main(int argc, char** argv) {
  if (argc != 3) {
    std::cerr << "Usage: " << argv[0] << " [HOSTNAME/IPADDRESS] [Port]\n";
    exit(EXIT_FAILURE);
  }

  std::string hostname = argv[1];
  std::string portnumber = argv[2];

  EchoClient* clientInst = new EchoClient();

  if (clientInst->connectToServer(hostname, portnumber)) {
    clientInst->startSystem();
  }

  clientInst->closeSystem();
  delete clientInst;
}
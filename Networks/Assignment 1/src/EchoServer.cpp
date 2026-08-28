#include "EchoServer.hpp"

#include <thread>

bool EchoServer::setupSystem(std::string port) {
  socketFD_ = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);

  if (socketFD_ < 0) {
    return false;
  }

  struct sockaddr_in serverSocketAddress{};

  serverSocketAddress.sin_family = AF_INET;
  serverSocketAddress.sin_addr.s_addr = htonl(INADDR_ANY);
  serverSocketAddress.sin_port = htons(std::stoi(port));

  if (bind(socketFD_, (struct sockaddr*)&serverSocketAddress,
           sizeof(serverSocketAddress)) < 0) {
    std::cerr << "Bind Failed\n";
    return false;
  }

  return true;
}

void EchoServer::serveClient(int clientSocketFD) {
  std::cout << "New Client connected!\n";
  char buffer[BUFFER_SIZE];

  while (true) {
    memset(buffer, 0, BUFFER_SIZE);
    ssize_t recvLen = recv(clientSocketFD, buffer, BUFFER_SIZE - 1, 0);

    if (recvLen <= 0) {
      break;
    }

    buffer[recvLen] = '\0';
    std::cout << "Server received: " << buffer << '\n';

    send(clientSocketFD, buffer, recvLen, 0);
  }

  ::close(clientSocketFD);
  std::cout << "Client disconnected.\n";
}

void EchoServer::startSystem() {
  if (listen(socketFD_, MAX_PENDING_REQS) < 0) {
    std::cerr << "Listen Failed\n";
    return;
  }

  std::cout << "Server listening...\n";

  while (true) {
    struct sockaddr_storage clientAddr;
    socklen_t clientAddrLen = sizeof(clientAddr);

    int clientSocket =
        accept(socketFD_, (struct sockaddr*)&clientAddr, &clientAddrLen);
    if (clientSocket < 0) {
      continue;
    }

    std::thread newClientThread(&EchoServer::serveClient, this, clientSocket);
    newClientThread.detach();
  }
}

void EchoServer::closeSystem() {
  if (socketFD_ != -1) {
    ::close(socketFD_);
    socketFD_ = -1;
  }
}

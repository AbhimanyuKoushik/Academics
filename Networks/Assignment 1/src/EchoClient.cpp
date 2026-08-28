#include "EchoClient.hpp"

EchoClient::EchoClient() {
  memset(&hints_, 0, sizeof(hints_));
  hints_.ai_family = AF_UNSPEC;
  hints_.ai_socktype = SOCK_STREAM;
  hints_.ai_protocol = 0;
}

void EchoClient::setHints(struct addrinfo hints) {
  if (hints.ai_socktype != SOCK_STREAM ||
      (hints.ai_protocol != 0 && hints.ai_protocol != IPPROTO_TCP)) {
    std::cerr << "EchoClient Supports TCP Only\n";
    return;
  }

  hints_.ai_family = hints.ai_family;
  hints_.ai_flags = hints.ai_flags;
}

bool EchoClient::connectToServer(std::string hostname, std::string port) {
  struct addrinfo *results, *results_ll_ptr;
  int getaddrResult =
      getaddrinfo(hostname.c_str(), port.c_str(), &hints_, &results);

  if (getaddrResult != 0) {
    std::cerr << "Connection Failed: " << gai_strerror(getaddrResult) << '\n';
    return false;
  }

  results_ll_ptr = results;
  while (results_ll_ptr != nullptr) {
    socketFD_ = socket(results_ll_ptr->ai_family, results_ll_ptr->ai_socktype,
                       results_ll_ptr->ai_protocol);

    if (socketFD_ == -1) {
      results_ll_ptr = results_ll_ptr->ai_next;
      continue;
    }

    if (::connect(socketFD_, results_ll_ptr->ai_addr,
                  results_ll_ptr->ai_addrlen) == -1) {
      ::close(socketFD_);
      socketFD_ = -1;
      results_ll_ptr = results_ll_ptr->ai_next;
      continue;
    }

    break;
  }

  freeaddrinfo(results);

  if (socketFD_ == -1) {
    std::cerr << "No Connection Found\n";
    return false;
  }

  return true;
}

void EchoClient::startSystem() {
  if (socketFD_ == -1) {
    std::cerr << "Error: You must call connectToServer() before start()!\n";
    return;
  }

  std::string stringtoEcho;
  std::string fullServerResponse;
  char buffer[BUFFER_SIZE];

  std::cout << "Connected! Type your message (or BYE to quit):\n";

  while (fullServerResponse != "BYE") {
    fullServerResponse = "";

    std::cin >> stringtoEcho;
    size_t echoStringLen = stringtoEcho.length();
    ssize_t sentLen = send(socketFD_, stringtoEcho.c_str(), echoStringLen, 0);

    unsigned int totalRecvLen = 0;
    while (totalRecvLen < sentLen) {
      ssize_t RecvLen = recv(socketFD_, buffer, BUFFER_SIZE - 1, 0);

      if (RecvLen <= 0) {
        break;
      }

      totalRecvLen += RecvLen;
      buffer[RecvLen] = '\0';
      fullServerResponse += buffer;
    }

    std::cout << "Server responded: " << fullServerResponse << '\n';
  }
}

void EchoClient::closeSystem() {
  if (socketFD_ != -1) {
    ::close(socketFD_);
    socketFD_ = -1;
  }
}

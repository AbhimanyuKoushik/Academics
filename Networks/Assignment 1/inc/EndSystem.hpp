#pragma once

#include <string.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <unistd.h>

#include <iostream>

constexpr int BUFFER_SIZE = 1024;

class EndSystem {
 protected:
  int socketFD_;

 public:
  EndSystem();
  virtual ~EndSystem();

  virtual void startSystem() = 0;
  virtual void closeSystem() = 0;
};

#include "EndSystem.hpp"

EndSystem::EndSystem() { socketFD_ = -1; }

EndSystem::~EndSystem() {
  if (socketFD_ != -1) {
    ::close(socketFD_);
  }
}

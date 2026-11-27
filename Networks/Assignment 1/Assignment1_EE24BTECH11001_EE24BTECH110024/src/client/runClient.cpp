#include <iostream>
#include <memory>

#include "../../inc/client.hpp"
#include "../../inc/transport.hpp"

#define TLS_4

int main(int argc, char* argv[]) {
#if defined(TLS_6)
  auto transport = std::make_unique<TLSTransport>();
  constexpr int family = AF_INET6;
#elif defined(TLS_4)
  auto transport = std::make_unique<TLSTransport>();
  constexpr int family = AF_INET;
#elif defined(TCP_6)
  auto transport = std::make_unique<TCPTransport>();
  constexpr int family = AF_INET6;
#elif defined(TCP_4)
  auto transport = std::make_unique<TCPTransport>();
  constexpr int family = AF_INET;
#endif
  if (argc < 3) {
    std::cerr << "Usage: " << argv[0] << " <PORT> " << "<DOMAIN>" << "\n";
    return 1;
  }
  unsigned long parsed_val = std::stoul(argv[1]);
  if (parsed_val > UINT16_MAX) {
    std::cerr << "Error: Port must be in range 0-65535\n";
    return 1;
  }

  uint16_t port = static_cast<uint16_t>(parsed_val);
  Client client(argv[2], port, std::move(transport), family);
  client.connect();

  for (;;) {
    std::string input;
    if (!(std::cin >> input)) break;

    client.send(input);
    std::cout << client.receive(512) << "\n";

    if (input == "BYE") break;
  }

  return 0;
}

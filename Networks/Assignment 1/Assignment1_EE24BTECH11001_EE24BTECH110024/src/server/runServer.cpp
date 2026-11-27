#include <iostream>
#include <memory>

#include "../../inc/server.hpp"
#include "../../inc/transport.hpp"

#define TLS_6

int main(int argc, char* argv[]) {
#if defined(TLS_6)
  auto sslCtx = createServerSSLContext(
      "/home/abhimanyukoushik/Documents/Academics/Networks/Assignment "
      "1/Assignment1_EE24BTECH11001_EE24BTECH110024/src/server/build/"
      "server.pem",
      "/home/abhimanyukoushik/Documents/Academics/Networks/Assignment "
      "1/Assignment1_EE24BTECH11001_EE24BTECH110024/src/server/build/"
      "server.key");
  auto transport = std::make_unique<TLSServerTransport>(sslCtx);
  constexpr int family = AF_INET6;
#elif defined(TLS_4)
  auto sslCtx = createServerSSLContext("server.pem", "server.key");
  auto transport = std::make_unique<TLSServerTransport>(sslCtx);
  constexpr int family = AF_INET;
#elif defined(TCP_6)
  auto transport = std::make_unique<TCPTransport>();
  constexpr int family = AF_INET6;
#elif defined(TCP_4)
  auto transport = std::make_unique<TCPTransport>();
  constexpr int family = AF_INET;
#endif

  if (argc < 2) {
    std::cerr << "Usage: " << argv[0] << " <PORT>\n";
    return 1;
  }
  unsigned long parsed_val = std::stoul(argv[1]);
  if (parsed_val > UINT16_MAX) {
    std::cerr << "Error: Port must be in range 0-65535\n";
    return 1;
  }

  uint16_t port = static_cast<uint16_t>(parsed_val);
  Server serverInst(port, family, std::move(transport));
  serverInst.run();

  return 0;
}

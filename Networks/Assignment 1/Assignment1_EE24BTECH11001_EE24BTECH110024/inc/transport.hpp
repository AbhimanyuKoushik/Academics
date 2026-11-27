#pragma once

#include <openssl/err.h>
#include <openssl/ssl.h>
#include <sys/socket.h>
#include <sys/types.h>

#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

class ITransport {
 public:
  virtual ~ITransport() = default;
  virtual std::unique_ptr<ITransport> clone() const = 0;
  virtual void handshake(int socketFd, const std::string& domain) = 0;
  virtual void send(const std::string& msg) = 0;
  virtual std::string receive(size_t maxLen = 1024) = 0;
};

class TCPTransport : public ITransport {
  int fd{-1};

 public:
  std::unique_ptr<ITransport> clone() const {
    return std::make_unique<TCPTransport>();
  }

  void handshake(int socketFd, const std::string& _) override { fd = socketFd; }

  void send(const std::string& msg) override {
    if (::send(fd, msg.c_str(), msg.length(), 0) == -1) {
      throw std::runtime_error("TCP send failed");
    }
  }

  std::string receive(size_t maxLen = 1024) override {
    std::vector<char> buffer(maxLen);
    ssize_t bytes = ::recv(fd, buffer.data(), maxLen - 1, 0);
    if (bytes <= 0) return "";
    return std::string(buffer.data(), static_cast<size_t>(bytes));
  }
};

class TLSTransport : public ITransport {
  std::unique_ptr<SSL_CTX, decltype(&SSL_CTX_free)> ctx{nullptr, SSL_CTX_free};
  std::unique_ptr<SSL, decltype(&SSL_free)> ssl{nullptr, SSL_free};

 public:
  TLSTransport() {
    SSL_CTX* rawCtx = SSL_CTX_new(TLS_client_method());
    if (!rawCtx) throw std::runtime_error("SSL_CTX_new failed");
    ctx.reset(rawCtx);

    SSL_CTX_set_verify(ctx.get(), SSL_VERIFY_PEER, nullptr);
    if (!SSL_CTX_load_verify_locations(ctx.get(), "ca.pem", nullptr)) {
      throw std::runtime_error("Failed to load local CA certificate");
    }
    /*
       if (!SSL_CTX_set_default_verify_paths(ctx.get())) {
       throw std::runtime_error("Failed to load default CA trust store");
       }
       */
  }

  std::unique_ptr<ITransport> clone() const {
    return std::make_unique<TLSTransport>();
  }

  void handshake(int socketFd, const std::string& domain) override {
    SSL* rawSsl = SSL_new(ctx.get());
    if (!rawSsl) throw std::runtime_error("SSL_new failed");
    ssl.reset(rawSsl);

    if (!SSL_set_fd(ssl.get(), socketFd)) {
      throw std::runtime_error("SSL_set_fd failed");
    }

    SSL_set_tlsext_host_name(ssl.get(), domain.c_str());
    SSL_set1_host(ssl.get(), domain.c_str());

    if (SSL_connect(ssl.get()) <= 0) {
      ERR_print_errors_fp(stderr);
      throw std::runtime_error("TLS handshake failed");
    }
  }

  void send(const std::string& msg) override {
    size_t written = 0;
    if (!SSL_write_ex(ssl.get(), msg.c_str(), msg.length(), &written)) {
      throw std::runtime_error("TLS send failed");
    }
  }

  std::string receive(size_t maxLen = 1024) override {
    std::vector<char> buffer(maxLen);
    size_t bytesRead = 0;
    if (SSL_read_ex(ssl.get(), buffer.data(), maxLen, &bytesRead)) {
      return std::string(buffer.data(), bytesRead);
    }
    return "";
  }
};

inline std::shared_ptr<SSL_CTX> createServerSSLContext(
    const std::string& certPath = "chain.pem",
    const std::string& keyPath = "pkey.pem") {
  SSL_CTX* rawCtx = SSL_CTX_new(TLS_server_method());
  if (!rawCtx) throw std::runtime_error("SSL_CTX_new failed");

  std::shared_ptr<SSL_CTX> ctx(rawCtx, SSL_CTX_free);

  SSL_CTX_set_options(ctx.get(), SSL_OP_IGNORE_UNEXPECTED_EOF |
                                     SSL_OP_NO_RENEGOTIATION |
                                     SSL_OP_CIPHER_SERVER_PREFERENCE);

  if (SSL_CTX_use_certificate_chain_file(ctx.get(), certPath.c_str()) <= 0) {
    throw std::runtime_error("Failed to load server certificate chain file");
  }

  if (SSL_CTX_use_PrivateKey_file(ctx.get(), keyPath.c_str(),
                                  SSL_FILETYPE_PEM) <= 0) {
    throw std::runtime_error("Failed to load server private key file");
  }

  SSL_CTX_set_verify(ctx.get(), SSL_VERIFY_NONE, nullptr);
  return ctx;
}

class TLSServerTransport : public ITransport {
  std::shared_ptr<SSL_CTX> ctx;
  std::unique_ptr<SSL, decltype(&SSL_free)> ssl{nullptr, SSL_free};

 public:
  explicit TLSServerTransport(std::shared_ptr<SSL_CTX> sharedCtx)
      : ctx(std::move(sharedCtx)) {}

  std::unique_ptr<ITransport> clone() const {
    return std::make_unique<TLSServerTransport>(ctx);
  }

  void handshake(int socketFd, const std::string& _) override {
    SSL* rawSsl = SSL_new(ctx.get());
    if (!rawSsl) throw std::runtime_error("SSL_new failed");
    ssl.reset(rawSsl);

    if (!SSL_set_fd(ssl.get(), socketFd)) {
      throw std::runtime_error("SSL_set_fd failed");
    }

    if (SSL_accept(ssl.get()) <= 0) {
      ERR_print_errors_fp(stderr);
      throw std::runtime_error("TLS handshake accept failed");
    }
  }

  void send(const std::string& msg) override {
    size_t written = 0;
    if (!SSL_write_ex(ssl.get(), msg.c_str(), msg.length(), &written)) {
      throw std::runtime_error("TLS send failed");
    }
  }

  std::string receive(size_t maxLen = 1024) override {
    std::vector<char> buffer(maxLen);
    size_t bytesRead = 0;
    if (SSL_read_ex(ssl.get(), buffer.data(), maxLen, &bytesRead)) {
      return std::string(buffer.data(), bytesRead);
    }
    return "";
  }
};

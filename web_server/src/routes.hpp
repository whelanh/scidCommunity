#pragma once

#include "base_manager.hpp"
#include "book_manager.hpp"
#include "security.hpp"
#include "uci_manager.hpp"
#include <httplib.h>

namespace scidweb {

void registerRoutes(httplib::Server& server, BaseManager& bases,
                    BookManager& books, UciManager& uci,
                    const SecurityGuard* security = nullptr);

} // namespace scidweb

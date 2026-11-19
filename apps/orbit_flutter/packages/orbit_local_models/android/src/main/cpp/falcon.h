#ifndef ORBIT_FALCON_H
#define ORBIT_FALCON_H

#include <atomic>
#include <functional>
#include <string>
#include <vector>

namespace orbit {

// Null on success, otherwise a stable error code (never input or paths).
const char *repack_falcon(const std::string &source, const std::string &target,
                          const std::atomic_bool &cancelled,
                          const std::function<void(int)> &progress);
const char *generate_falcon(const std::string &file, const std::string &prompt,
                            const std::vector<std::string> &history,
                            const std::atomic_bool &cancelled,
                            const std::function<void(const char *, int)> &on_token);

}  // namespace orbit
#endif

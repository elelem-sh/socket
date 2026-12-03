# Changelog

## 0.1.0 (2026-12-03)


### ⚠ BREAKING CHANGES

* serve an elelem session on a unix socket with elelem --sock

### Features

* find the node's socket where elelem-node listens, in a 0700 directory of the user's own ([7183231](https://github.com/elelem-sh/socket/commit/71832316ecc7144a5a95b84e5b275f933e9d0fd9))
* post to the node over its Unix socket the way Elelem::HTTP posts, streaming the reply ([b45d698](https://github.com/elelem-sh/socket/commit/b45d69879939c7662bcc4134b48544600f57e68e))
* read the node's token from a 0600 node.token beside the socket, and none when there is no file ([5187f71](https://github.com/elelem-sh/socket/commit/5187f715bfe9fa253281c6e2ddf8a61604c9a3b3))
* register provider socket, an unchanged Elelem::OpenAI::Provider talking to elelem-node ([dda2881](https://github.com/elelem-sh/socket/commit/dda2881a470b72393b3a95aa84fd166bb74e5e4a))
* serve an elelem session on a unix socket with elelem --sock ([3540f1b](https://github.com/elelem-sh/socket/commit/3540f1b19f9b29cb0bbb639a199155f2475d1698))

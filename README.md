# elelem-socket

A provider plugin for [elelem](https://elelem.sh) that talks to a local
[elelem-node](https://github.com/elelem-sh/node) over its Unix socket.
It hands a small Unix-socket client to the provider in
[elelem-openai](https://github.com/elelem-sh/openai), unchanged.

## Install

```sh
gem install elelem-socket
```

## Use

```sh
elelem-node serve -m qwen3-4b
elelem -p socket
```

* `ELELEM_NODE_SOCKET`: the node's socket. By default it is where the node
  listens by default: `$XDG_RUNTIME_DIR/elelem/node.sock`, or
  `$XDG_STATE_HOME/elelem/node.sock`, or `~/.local/state/elelem/node.sock`
* `ELELEM_NODE_MODEL`: the model, when `--model` is not given

With no model set, elelem asks the node which model it serves. A variable
that is set but empty counts as unset.

The node keeps a token in `node.token`, beside its socket. elelem sends it
as a bearer token, and reads it again once if the node refuses it, since a
node that restarts has a new one. With no `node.token`, elelem sends no
token, which is what a node that writes none expects.

elelem refuses a socket in a directory that is not your own with mode
0700, and a token that is not a file of your own with mode 0600 or less.

When no node is listening, elelem stops and says how to start one.

## Development

```sh
bin/setup
bin/test
bin/lint
```

To run the tests against a real node too:

```sh
ELELEM_NODE_PATH=path/to/elelem-node ELELEM_NODE_TEST_MODEL=path/to/stories260K.gguf bin/test
```

## License

MIT. See LICENSE.txt.

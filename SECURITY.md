# Security

Report vulnerabilities privately via GitHub Security Advisories
("Security" tab → "Report a vulnerability") on this repository or on
[`bahira/xeno`](https://github.com/bahira/xeno).

Please do not open a public issue for a vulnerability, and never paste secrets,
tokens or private model weights into an issue or a pull request.

The codec parses untrusted byte streams: out-of-bounds reads, integer overflows
and buffer sizing on malformed input are exactly the kind of report wanted.
Include the smallest input that reproduces it, and the command.

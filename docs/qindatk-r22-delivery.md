<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# QindaTK r22: semantic accounting agent operations

Pins QindaTK 7109c8a9, based directly on installed r21/a29a3fd3, preserving
the application-owned global-menu guard. Adds AgentServiceCatalog, explicitly
read-only semantic queries under the existing Read grant, and CLI JSON input
files/stdin. The shared library ABI/subslot stays 0/18. Static-agent consumers
must rebuild to use the new calls.

All four agent/scoped-agent test targets pass, including 1,100 uncached reads,
write receipt replay, revocation, stale revisions, argument validation,
64-bit overflow, default arguments, target destruction, and real CLI/MCP
routing. No live desktop window or model worker was launched. Existing recipes
and archive rows are retained. QindaBooks app acceptance is tracked in its own
repository; this package does not claim QuickBooks feature parity.

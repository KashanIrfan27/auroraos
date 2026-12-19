# Display a concise AuroraOS status banner on interactive TTY login
if [ -n "${PS1:-}" ] && [ "${TERM:-}" != "dumb" ]; then
  if [ -t 0 ] && [ "$(tty 2>/dev/null || true)" = "/dev/tty1" ]; then
    clear || true
    echo ""
    echo "  +------------------------------------------------------------+"
    echo "  |  AuroraOS 1.0 (Nebula) — Phase 1 Minimal Live Boot        |"
    echo "  |  Base: Debian 13 (trixie) | Kernel: $(uname -r)           |"
    echo "  +------------------------------------------------------------+"
    echo ""
    free -m
    echo ""
    echo "  Commands:"
    echo "    aurora-sysinfo        Show UEFI, RAM, firmware, and disk summary"
    echo "    sudo aurora-boot-report  Save full Phase 1 verification report"
    echo "    sudo os-prober        Detect Windows / other OS (read-only)"
    echo ""
  fi
fi

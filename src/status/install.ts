// Local pairing commands for Antigravity Browse (agy-browse).
const LOCAL_PAIR = "agy-browse pair"
const LOCAL_PAIR_FULL = ".\\bin\\agy-browse.exe pair"
const REMOTE_PAIR = "agy-browse set hostname 0.0.0.0 && agy-browse pair"

const windows = typeof navigator !== "undefined" && /Windows/i.test(navigator.userAgent)

export type InstallMethod = {
  id: string
  label: string
  command: string
  title: string
}

const cliPair: InstallMethod = { id: "pair", label: "agy-browse", command: LOCAL_PAIR, title: "Run this in your terminal" }
const winPair: InstallMethod = { id: "powershell", label: "PowerShell", command: LOCAL_PAIR_FULL, title: "Run this in PowerShell" }
const remotePair: InstallMethod = { id: "remote", label: "Remote", command: REMOTE_PAIR, title: "Run this on the relay machine" }

export const installMethods = windows ? [winPair, cliPair] : [cliPair]
export const remoteInstallMethods = [remotePair]

export const installMethod = installMethods[0]!
export const remoteInstallMethod = remoteInstallMethods[0]!

export const installCommand = installMethod.command

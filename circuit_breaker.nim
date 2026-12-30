import std/[times]
import mini_ia

type
  CircuitState* = enum
    csClosed = "Closed", csHalfOpen = "HalfOpen", csOpen = "Open"

  CircuitBreaker* = ref object
    id*: string
    state*: CircuitState
    failureCount*: int
    maxFailures*: int
    baseCooldownSec*: int
    maxCooldownSec*: int
    lastFailureTime*: float
    cooldownSec*: int
    miniIa: MiniIaLolIdle
    sucessosSeguidos: int

proc newCircuitBreaker*(id: string, maxFailures = 2, baseCooldown = 900, maxCooldown = 3600): CircuitBreaker =
  result = CircuitBreaker(
    id: id,
    state: csClosed,
    failureCount: 0,
    maxFailures: maxFailures,
    baseCooldownSec: baseCooldown,
    maxCooldownSec: maxCooldown,
    lastFailureTime: 0.0,
    cooldownSec: baseCooldown,
    miniIa: novaMiniIaLolIdle(),
    sucessosSeguidos: 0
  )

proc canExecute*(cb: CircuitBreaker): bool =
  case cb.state
  of csClosed:
    return true
  of csHalfOpen:
    return true
  of csOpen:
    let elapsed = epochTime() - cb.lastFailureTime
    if elapsed >= cb.cooldownSec.float:
      cb.state = csHalfOpen
      return true
    return false

proc medidasIa(cb: CircuitBreaker): MedidasLolIdle =
  MedidasLolIdle(
    falhasRecentes: cb.failureCount.float,
    sucessosSeguidos: cb.sucessosSeguidos.float,
    contasAtivas: 1.0,
    minutosAberto: if cb.lastFailureTime > 0.0:
                     (epochTime() - cb.lastFailureTime) / 60.0
                   else: 0.0)

proc recordSuccess*(cb: CircuitBreaker) =
  inc cb.sucessosSeguidos
  # Mini IA especialista: ajusta so o cooldown base do save,
  # com limite; a dobra ate o teto segue como estava.
  let medidas = cb.medidasIa()
  cb.miniIa.registrarResultado(medidas, true)
  cb.failureCount = 0
  cb.cooldownSec = cb.miniIa.cooldownBaseSeg(medidas,
                                             cb.baseCooldownSec)
  cb.state = csClosed

proc recordFailure*(cb: CircuitBreaker) =
  cb.sucessosSeguidos = 0
  cb.miniIa.registrarResultado(cb.medidasIa(), false)
  cb.failureCount.inc()
  cb.lastFailureTime = epochTime()
  if cb.failureCount >= cb.maxFailures:
    cb.state = csOpen
    cb.cooldownSec = min(cb.cooldownSec * 2, cb.maxCooldownSec)
    echo "🚨 [CircuitBreaker] Conta ", cb.id, " desarmada por ", cb.cooldownSec, "s."

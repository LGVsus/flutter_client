// SPDX-License-Identifier: AGPL-3.0-or-later

package dev.fluxer.mesh.sync

import dev.fluxer.mesh.generateMeshSigningIdentity
import dev.fluxer.mesh.relay.MeshRelayClient
import dev.fluxer.mesh.relay.MeshRelayError
import dev.fluxer.mesh.relay.MeshRelayResult

private const val SIGNAL_USER_ID = "100000000000000001"
private const val SIGNAL_REGISTRATION_SECRET = "test-secret"
private const val SIGNAL_BASE_TIME_MS = 1797537600000L

private class SignalNode(
	val engine: MeshSyncEngine,
	val nodeId: String,
)

private fun signalCheck(condition: Boolean, message: String) {
	if (!condition) throw AssertionError(message)
}

private fun <T> MeshRelayResult<T>.signalOk(label: String): T =
	when (this) {
		is MeshRelayResult.Ok -> value
		is MeshRelayResult.Failed -> throw AssertionError("$label failed: ${error.message}")
	}

fun main() {
	val clock: () -> Long = { SIGNAL_BASE_TIME_MS }
	val relay = InMemoryMeshRelay(clock, SIGNAL_REGISTRATION_SECRET)

	fun newNode(): SignalNode {
		val identity = generateMeshSigningIdentity()
		val engine = MeshSyncEngine(
			identity = identity,
			userId = SIGNAL_USER_ID,
			store = InMemoryMeshLocalStore(),
			relay = MeshRelayClient(identity, relay, clock),
			clock = clock,
		)
		return SignalNode(engine, identity.nodeId)
	}

	val nodeA = newNode()
	val nodeB = newNode()
	nodeA.engine.register(SIGNAL_REGISTRATION_SECRET).signalOk("register A")
	nodeB.engine.register(SIGNAL_REGISTRATION_SECRET).signalOk("register B")

	signalCheck(
		nodeB.engine.pollSignals().signalOk("empty poll").isEmpty(),
		"Empty mailbox must return no signals",
	)

	nodeA.engine.sendSignal(nodeB.nodeId, "{\"t\":\"have-q\"}").signalOk("send A->B")
	signalCheck(relay.pendingSignals(nodeB.nodeId) == 1, "Signal must be queued for the target")
	signalCheck(relay.storedEventCount(nodeA.nodeId) == 0, "Signals must not enter the event log")

	val received = nodeB.engine.pollSignals().signalOk("poll B")
	signalCheck(received.size == 1, "Target must receive its pending signal")
	val signal = received.single()
	signalCheck(signal.from == nodeA.nodeId, "Signal must expose the authenticated sender")
	signalCheck(signal.payload == "{\"t\":\"have-q\"}", "Signal payload must be preserved")
	signalCheck(signal.at == SIGNAL_BASE_TIME_MS, "Signal must expose the relay timestamp")
	signalCheck(signal.id.isNotBlank(), "Signal must have an id")
	signalCheck(
		nodeB.engine.pollSignals().signalOk("second poll").isEmpty(),
		"Polled signals must be removed from the mailbox",
	)

	nodeA.engine.sendSignal(nodeB.nodeId, "one").signalOk("send one")
	nodeA.engine.sendSignal(nodeB.nodeId, "two").signalOk("send two")
	val limited = nodeB.engine.pollSignals(limit = 1).signalOk("limited poll")
	signalCheck(limited.size == 1 && limited.single().payload == "one", "Limit must return oldest signals")
	val rest = nodeB.engine.pollSignals().signalOk("rest poll")
	signalCheck(rest.size == 1 && rest.single().payload == "two", "Remaining signals must be kept")

	val invalidTarget = nodeA.engine.sendSignal("node_does_not_exist", "x")
	signalCheck(
		invalidTarget is MeshRelayResult.Failed &&
			(invalidTarget.error as? MeshRelayError.Rejected)?.code == "invalid_target",
		"Invalid target format must be rejected",
	)
	val unknownTarget = nodeA.engine.sendSignal("node_00000000000000000000000000000000", "x")
	signalCheck(
		unknownTarget is MeshRelayResult.Failed &&
			(unknownTarget.error as? MeshRelayError.Rejected)?.code == "unknown_target",
		"Unknown target must be rejected",
	)

	val selfTarget = nodeA.engine.sendSignal(nodeA.nodeId, "x")
	signalCheck(
		selfTarget is MeshRelayResult.Failed,
		"Self-targeted signals must be rejected",
	)

	var threw = false
	try {
		nodeB.engine.pollSignals(limit = 0)
	} catch (_: IllegalArgumentException) {
		threw = true
	}
	signalCheck(threw, "Non-positive poll limit must be rejected")

	threw = false
	try {
		nodeA.engine.sendSignal(nodeB.nodeId, "")
	} catch (_: IllegalArgumentException) {
		threw = true
	}
	signalCheck(threw, "Empty signal payload must be rejected")
}

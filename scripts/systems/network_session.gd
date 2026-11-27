extends Node
## ENet connection scaffold. This is NOT a hardened public production server.
signal connection_status_changed(status: String)
signal player_roster_changed(roster: Dictionary)
const DEFAULT_PORT := 29090
const MAX_CLIENTS := 200
var player_roster: Dictionary = {}
var local_player_name := "Citizen"
var connection_status := "offline"
func host_server(port: int = DEFAULT_PORT, max_clients: int = MAX_CLIENTS) -> Error:
    close_session()
    var peer := ENetMultiplayerPeer.new()
    var result := peer.create_server(clampi(port, 1024, 65535), clampi(max_clients, 1, 200))
    if result != OK:
        _set_status("host_failed")
        return result
    multiplayer.multiplayer_peer = peer
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    player_roster[1] = {"id":1,"name":local_player_name}
    _set_status("hosting")
    player_roster_changed.emit(player_roster.duplicate(true))
    return OK
func join_server(address: String, port: int = DEFAULT_PORT, display_name: String = "Citizen") -> Error:
    close_session()
    if address.strip_edges().is_empty(): return ERR_INVALID_PARAMETER
    local_player_name = display_name.strip_edges().substr(0, 24)
    var peer := ENetMultiplayerPeer.new()
    var result := peer.create_client(address.strip_edges(), clampi(port, 1024, 65535))
    if result != OK:
        _set_status("join_failed")
        return result
    multiplayer.multiplayer_peer = peer
    _set_status("connecting")
    return OK
func close_session() -> void:
    if multiplayer.multiplayer_peer != null:
        multiplayer.multiplayer_peer.close()
        multiplayer.multiplayer_peer = null
    player_roster.clear()
    _set_status("offline")
func _on_peer_connected(peer_id: int) -> void:
    if not multiplayer.is_server(): return
    player_roster[peer_id] = {"id":peer_id,"name":"Citizen"}
    player_roster_changed.emit(player_roster.duplicate(true))
    _broadcast_roster.rpc(player_roster)
func _on_peer_disconnected(peer_id: int) -> void:
    player_roster.erase(peer_id)
    player_roster_changed.emit(player_roster.duplicate(true))
    if multiplayer.is_server(): _broadcast_roster.rpc(player_roster)
@rpc("authority", "call_local", "reliable")
func _broadcast_roster(roster: Dictionary) -> void:
    player_roster = roster.duplicate(true)
    player_roster_changed.emit(player_roster.duplicate(true))
func _set_status(value: String) -> void:
    connection_status = value
    connection_status_changed.emit(value)

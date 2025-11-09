"""
Case Closed AI Agent - Advanced Tron Strategy

Strategy Overview:
1. Flood Fill Space Evaluation - Maximizes reachable territory for each move
2. Voronoi Territory Control - Claims more board space than opponent
3. Survival Heuristics - Avoids getting boxed into corners
4. Adaptive Boost Usage - Uses boosts strategically for escape or territory gain
5. Multi-factor Move Scoring - Combines spatial awareness, territory, and safety

Key Features:
- Torus topology support (wraparound grid)
- Real-time space availability analysis
- Opponent position tracking
- Smart boost management (3 boosts per game)
- Defensive positioning in early game
- Aggressive territory claiming in mid-game
"""

import os
import uuid
from flask import Flask, request, jsonify
from threading import Lock
from collections import deque

from case_closed_game import Game, Direction, GameResult

# Flask API server setup
app = Flask(__name__)

GLOBAL_GAME = Game()
LAST_POSTED_STATE = {}

game_lock = Lock()
 
PARTICIPANT = "ParticipantX"
AGENT_NAME = "AgentX"

# Game constants
GRID_HEIGHT = 18
GRID_WIDTH = 20

def torus_wrap(x, y):
    """Apply torus topology (wraparound) to coordinates."""
    return (x % GRID_WIDTH, y % GRID_HEIGHT)

def get_next_position(pos, direction):
    """Get next position given current position and direction."""
    x, y = pos
    if direction == "UP":
        return torus_wrap(x, y - 1)
    elif direction == "DOWN":
        return torus_wrap(x, y + 1)
    elif direction == "LEFT":
        return torus_wrap(x - 1, y)
    elif direction == "RIGHT":
        return torus_wrap(x + 1, y)
    return pos

def is_position_safe(pos, board):
    """Check if a position is safe (not occupied by a trail)."""
    x, y = pos
    if board is None or y >= len(board) or x >= len(board[0]):
        return False
    return board[y][x] == 0  # 0 = EMPTY, 1 = AGENT trail

def get_current_direction(trail):
    """Determine current direction from trail."""
    if len(trail) < 2:
        return "RIGHT"

    head = trail[-1]
    prev = trail[-2]

    dx = head[0] - prev[0]
    dy = head[1] - prev[1]

    # Normalize for torus wrapping
    if abs(dx) > GRID_WIDTH // 2:
        dx = -1 if dx > 0 else 1
    if abs(dy) > GRID_HEIGHT // 2:
        dy = -1 if dy > 0 else 1

    if dx == 1:
        return "RIGHT"
    elif dx == -1:
        return "LEFT"
    elif dy == 1:
        return "DOWN"
    elif dy == -1:
        return "UP"

    return "RIGHT"

def get_valid_directions(current_dir):
    """Get all valid directions (excluding backward move)."""
    opposite = {"UP": "DOWN", "DOWN": "UP", "LEFT": "RIGHT", "RIGHT": "LEFT"}
    all_dirs = ["UP", "DOWN", "LEFT", "RIGHT"]

    # Remove opposite direction (can't go backwards)
    if current_dir in opposite:
        all_dirs.remove(opposite[current_dir])

    return all_dirs

def flood_fill(start_pos, board, max_depth=50):
    """
    Perform flood fill from start position to count reachable spaces.
    Limited depth for performance.
    """
    if board is None:
        return 0

    visited = set()
    queue = deque([start_pos])
    visited.add(start_pos)
    count = 0

    while queue and count < max_depth:
        pos = queue.popleft()
        count += 1

        # Check all four directions
        for direction in ["UP", "DOWN", "LEFT", "RIGHT"]:
            next_pos = get_next_position(pos, direction)

            if next_pos not in visited and is_position_safe(next_pos, board):
                visited.add(next_pos)
                queue.append(next_pos)

    return count

def calculate_voronoi_score(my_pos, opponent_pos, board):
    """
    Calculate approximate territory control using distance-based Voronoi.
    Returns score: positive = we control more, negative = opponent controls more.
    """
    if board is None:
        return 0

    my_territory = 0
    opponent_territory = 0

    # Sample key positions rather than checking every cell for performance
    sample_step = 2

    for y in range(0, GRID_HEIGHT, sample_step):
        for x in range(0, GRID_WIDTH, sample_step):
            if board[y][x] == 0:  # Empty cell
                # Calculate Manhattan distance with torus wrapping
                my_dist = min(
                    abs(x - my_pos[0]) + abs(y - my_pos[1]),
                    abs(x - my_pos[0] + GRID_WIDTH) + abs(y - my_pos[1]),
                    abs(x - my_pos[0] - GRID_WIDTH) + abs(y - my_pos[1]),
                    abs(x - my_pos[0]) + abs(y - my_pos[1] + GRID_HEIGHT),
                    abs(x - my_pos[0]) + abs(y - my_pos[1] - GRID_HEIGHT)
                )

                opp_dist = min(
                    abs(x - opponent_pos[0]) + abs(y - opponent_pos[1]),
                    abs(x - opponent_pos[0] + GRID_WIDTH) + abs(y - opponent_pos[1]),
                    abs(x - opponent_pos[0] - GRID_WIDTH) + abs(y - opponent_pos[1]),
                    abs(x - opponent_pos[0]) + abs(y - opponent_pos[1] + GRID_HEIGHT),
                    abs(x - opponent_pos[0]) + abs(y - opponent_pos[1] - GRID_HEIGHT)
                )

                if my_dist < opp_dist:
                    my_territory += 1
                elif opp_dist < my_dist:
                    opponent_territory += 1

    return my_territory - opponent_territory

def evaluate_move(pos, direction, board, opponent_pos, current_turn):
    """
    Evaluate the quality of a move direction.
    Returns a score (higher is better).
    """
    next_pos = get_next_position(pos, direction)

    # Immediate death check
    if not is_position_safe(next_pos, board):
        return -10000

    # Calculate reachable space from this position
    reachable_space = flood_fill(next_pos, board, max_depth=60)

    # Calculate territory control
    voronoi_score = calculate_voronoi_score(next_pos, opponent_pos, board)

    # Distance to opponent (avoid getting too close early game)
    opp_distance = abs(next_pos[0] - opponent_pos[0]) + abs(next_pos[1] - opponent_pos[1])

    # Prefer positions with more open neighbors (avoid corners)
    open_neighbors = 0
    for d in ["UP", "DOWN", "LEFT", "RIGHT"]:
        neighbor = get_next_position(next_pos, d)
        if is_position_safe(neighbor, board):
            open_neighbors += 1

    # Combine heuristics with weights
    score = (
        reachable_space * 2.0 +          # Prioritize space availability
        voronoi_score * 1.5 +             # Territory control
        open_neighbors * 3.0 +            # Avoid corners
        (opp_distance * 0.5 if current_turn < 20 else 0)  # Keep distance early game
    )

    return score

def should_use_boost(board, my_pos, opponent_pos, boosts_remaining, turn_count, best_dir):
    """
    Determine if we should use a boost on this turn.
    """
    if boosts_remaining <= 0:
        return False

    # Don't use boost very early
    if turn_count < 10:
        return False

    # Check if boost move would be safe
    next_pos = get_next_position(my_pos, best_dir)
    next_next_pos = get_next_position(next_pos, best_dir)

    if not is_position_safe(next_pos, board) or not is_position_safe(next_next_pos, board):
        return False

    # Calculate space after boost
    space_after_boost = flood_fill(next_next_pos, board, max_depth=40)

    # Use boost in mid-game when we have decent space
    if 15 <= turn_count <= 80 and space_after_boost > 30:
        return True

    # Use boost if we're running out of space (emergency escape)
    current_space = flood_fill(my_pos, board, max_depth=40)
    if current_space < 20 and space_after_boost > current_space * 1.5:
        return True

    # Save last boost for endgame
    if boosts_remaining == 1 and turn_count < 120:
        return False

    return False

def decide_best_move(state, player_number, boosts_remaining):
    """
    Main decision function - analyzes game state and returns best move.
    """
    # Extract state information
    board = state.get("board")
    turn_count = state.get("turn_count", 0)

    if player_number == 1:
        my_trail = state.get("agent1_trail", [])
        opponent_trail = state.get("agent2_trail", [])
    else:
        my_trail = state.get("agent2_trail", [])
        opponent_trail = state.get("agent1_trail", [])

    # Safety checks
    if not my_trail:
        return "RIGHT"

    my_pos = tuple(my_trail[-1]) if my_trail else (0, 0)
    opponent_pos = tuple(opponent_trail[-1]) if opponent_trail else (0, 0)

    # Get current direction and valid moves
    current_dir = get_current_direction(my_trail)
    valid_directions = get_valid_directions(current_dir)

    # Evaluate all valid directions
    best_dir = None
    best_score = -float('inf')

    for direction in valid_directions:
        score = evaluate_move(my_pos, direction, board, opponent_pos, turn_count)

        # Slight preference for continuing straight (momentum)
        if direction == current_dir:
            score += 1.0

        if score > best_score:
            best_score = score
            best_dir = direction

    # Fallback to any safe direction if no good option
    if best_dir is None or best_score == -10000:
        for direction in valid_directions:
            next_pos = get_next_position(my_pos, direction)
            if is_position_safe(next_pos, board):
                best_dir = direction
                break

    # Default to current direction if all else fails
    if best_dir is None:
        best_dir = current_dir

    # Decide whether to use boost
    use_boost = should_use_boost(board, my_pos, opponent_pos, boosts_remaining, turn_count, best_dir)

    if use_boost:
        return f"{best_dir}:BOOST"
    else:
        return best_dir


@app.route("/", methods=["GET"])
def info():
    """Basic health/info endpoint used by the judge to check connectivity.

    Returns participant and agent_name (so Judge.check_latency can create Agent objects).
    """
    return jsonify({"participant": PARTICIPANT, "agent_name": AGENT_NAME}), 200


def _update_local_game_from_post(data: dict):
    """Update the local GLOBAL_GAME using the JSON posted by the judge.

    The judge posts a dictionary with keys matching the Judge.send_state payload
    (board, agent1_trail, agent2_trail, agent1_length, agent2_length, agent1_alive,
    agent2_alive, agent1_boosts, agent2_boosts, turn_count).
    """
    with game_lock:
        LAST_POSTED_STATE.clear()
        LAST_POSTED_STATE.update(data)

        if "board" in data:
            try:
                GLOBAL_GAME.board.grid = data["board"]
            except Exception:
                pass

        if "agent1_trail" in data:
            GLOBAL_GAME.agent1.trail = deque(tuple(p) for p in data["agent1_trail"]) 
        if "agent2_trail" in data:
            GLOBAL_GAME.agent2.trail = deque(tuple(p) for p in data["agent2_trail"]) 
        if "agent1_length" in data:
            GLOBAL_GAME.agent1.length = int(data["agent1_length"])
        if "agent2_length" in data:
            GLOBAL_GAME.agent2.length = int(data["agent2_length"])
        if "agent1_alive" in data:
            GLOBAL_GAME.agent1.alive = bool(data["agent1_alive"])
        if "agent2_alive" in data:
            GLOBAL_GAME.agent2.alive = bool(data["agent2_alive"])
        if "agent1_boosts" in data:
            GLOBAL_GAME.agent1.boosts_remaining = int(data["agent1_boosts"])
        if "agent2_boosts" in data:
            GLOBAL_GAME.agent2.boosts_remaining = int(data["agent2_boosts"])
        if "turn_count" in data:
            GLOBAL_GAME.turns = int(data["turn_count"])


@app.route("/send-state", methods=["POST"])
def receive_state():
    """Judge calls this to push the current game state to the agent server.

    The agent should update its local representation and return 200.
    """
    data = request.get_json()
    if not data:
        return jsonify({"error": "no json body"}), 400
    _update_local_game_from_post(data)
    return jsonify({"status": "state received"}), 200


@app.route("/send-move", methods=["GET"])
def send_move():
    """Judge calls this (GET) to request the agent's move for the current tick.

    Query params the judge sends (optional): player_number, attempt_number,
    random_moves_left, turn_count. Agents can use this to decide.
    
    Return format: {"move": "DIRECTION"} or {"move": "DIRECTION:BOOST"}
    where DIRECTION is UP, DOWN, LEFT, or RIGHT
    and :BOOST is optional to use a speed boost (move twice)
    """
    player_number = request.args.get("player_number", default=1, type=int)

    with game_lock:
        state = dict(LAST_POSTED_STATE)   
        my_agent = GLOBAL_GAME.agent1 if player_number == 1 else GLOBAL_GAME.agent2
        boosts_remaining = my_agent.boosts_remaining
   
    # -----------------your code here-------------------
    # Advanced strategy combining multiple heuristics
    move = decide_best_move(state, player_number, boosts_remaining)
    # -----------------end code here--------------------

    return jsonify({"move": move}), 200


@app.route("/end", methods=["POST"])
def end_game():
    """Judge notifies agent that the match finished and provides final state.

    We update local state for record-keeping and return OK.
    """
    data = request.get_json()
    if data:
        _update_local_game_from_post(data)
    return jsonify({"status": "acknowledged"}), 200


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "5008"))
    # Use debug=False for Windows stability, or set use_reloader=False
    app.run(host="0.0.0.0", port=port, debug=False)

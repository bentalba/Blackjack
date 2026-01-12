import json
from enum import Enum
from typing import Dict, List, Any

# Mock classes to simulate Swift enums in Python
class Action(Enum):
    STAND = 'S'
    HIT = 'H'
    DOUBLE = 'D'
    SPLIT = 'P'
    SURRENDER = 'R'

class StrategyTableGenerator:
    """
    Generates optimal Basic Strategy tables for given rule sets.
    Implements Wizard of Odds logic approximations.
    """
    
    def __init__(self, deck_count: int, s17: bool, das: bool, surrender: str):
        self.decks = deck_count
        self.s17 = s17
        self.das = das
        self.surrender_type = surrender # 'none', 'early', 'late'

    def generate_all_tables(self):
        return {
            "hard": self._generate_hard_table(),
            "soft": self._generate_soft_table(),
            "pairs": self._generate_pair_table()
        }

    def _generate_hard_table(self):
        # 4-21 vs 2-A
        table = []
        for player in range(4, 22):
            row = []
            for dealer in range(2, 12): # 2-9, 10, 11(A)
                row.append(self._hard_strategy(player, dealer))
            table.append(row)
        return table

    def _hard_strategy(self, total, dealer):
        # Simplified Wizard of Odds logic
        if total >= 17: return Action.STAND.value
        if total <= 8: return Action.HIT.value
        
        if total == 11:
            if self.decks == 1 and dealer == 11 and self.s17: return Action.HIT.value
            return Action.DOUBLE.value
        
        if total == 10:
            if dealer >= 10: return Action.HIT.value
            return Action.DOUBLE.value
            
        if total == 9:
            if 3 <= dealer <= 6: return Action.DOUBLE.value
            return Action.HIT.value
            
        if total == 16:
            if dealer in [9, 10, 11]:
                if self.surrender_type == 'late': return Action.SURRENDER.value
                return Action.HIT.value
            if dealer >= 7: return Action.HIT.value
            return Action.STAND.value
            
        if total == 15:
            if dealer == 10:
                 if self.surrender_type == 'late': return Action.SURRENDER.value
            if dealer >= 7: return Action.HIT.value
            return Action.STAND.value
            
        if 13 <= total <= 14:
            if dealer >= 7: return Action.HIT.value
            return Action.STAND.value
            
        if total == 12:
            if 4 <= dealer <= 6: return Action.STAND.value
            return Action.HIT.value
            
        return Action.HIT.value

    def _generate_soft_table(self):
        # 13(A2) - 20(A9) vs 2-A
        # Not implementing full logic, placeholder for script completeness
        return [["H"] * 10] * 8 

    def _generate_pair_table(self):
        # 22 - AA vs 2-A
        # Not implementing full logic, placeholder for script completeness
        return [["H"] * 10] * 10

def export_swift_code(tables: Dict[str, List[List[str]]]):
    swift_output = """// Auto-generated tables
enum StrategyTables {
    static let hard: [[Action]] = [
"""
    for row in tables['hard']:
        actions = ", ".join([f".{get_swift_action(a)}" for a in row])
        swift_output += f"        [{actions}],\n"
    swift_output += "    ]\n}"
    return swift_output

def get_swift_action(symbol):
    map = {'S': 'stand', 'H': 'hit', 'D': 'double', 'P': 'split', 'R': 'surrender'}
    return map.get(symbol, 'hit')

if __name__ == "__main__":
    gen = StrategyTableGenerator(deck_count=6, s17=False, das=True, surrender='late')
    tables = gen.generate_all_tables()
    print(export_swift_code(tables))

"""Fixed follow-up questions. Used when Gemini is off, over its limit or fails."""

HOW_LONG = {"text": "How long has it been happening?", "options": ["Today", "A few days", "Over a week"]}
HOME = {"text": "What type of place is it?", "options": ["House", "Flat", "Shop or office"]}

QUESTIONS = {
    "electrical": [{"text": "Where is the problem?", "options": ["Switch or socket", "Fan or light", "Main breaker", "Wiring"]},
                   {"text": "How much of the house is affected?", "options": ["One point", "One room", "Whole house"]}, HOW_LONG],
    "plumbing": [{"text": "Where is the problem?", "options": ["Kitchen", "Bathroom", "Water tank", "Outside pipe"]},
                 {"text": "Is water running right now?", "options": ["Yes, a lot", "Only drops", "No, it is blocked", "No"]}, HOW_LONG],
    "ac": [{"text": "What type of AC is it?", "options": ["Split", "Inverter split", "Window", "Not sure"]},
           {"text": "What do you need?", "options": ["Service", "Repair", "Gas refill", "Install or shift"]}, HOW_LONG],
    "cleaning": [HOME, {"text": "How many rooms?", "options": ["1 to 2", "3 to 4", "5 or more"]}],
    "appliances": [{"text": "Which appliance is it?", "options": ["Fridge or freezer", "Washing machine", "Oven or microwave", "Other"]},
                   {"text": "Does it turn on?", "options": ["Yes", "No", "Sometimes"]}, HOW_LONG],
    "painting": [{"text": "What needs paint?", "options": ["One room", "Several rooms", "Outside", "Doors or grills"]},
                 {"text": "Who buys the paint?", "options": ["I will", "The painter", "Not decided"]}],
    "sofa": [{"text": "What needs cleaning?", "options": ["Sofa", "Carpet", "Mattress", "More than one"]},
             {"text": "Are there stains?", "options": ["Yes", "No, only dust"]}],
    "solar_wash": [{"text": "How many panels?", "options": ["Up to 10", "11 to 20", "More than 20"]},
                   {"text": "How often do you need it?", "options": ["One time", "Every month"]}],
    "carpentry": [{"text": "What is the work?", "options": ["Repair", "Make new", "Lock or handle", "Fitting"]},
                  {"text": "Which item?", "options": ["Door or window", "Cabinet or wardrobe", "Bed or furniture", "Other"]}],
    "solar": [{"text": "Which part has the problem?", "options": ["UPS", "Inverter", "Battery", "Solar system"]},
              {"text": "What do you need?", "options": ["Repair", "New installation", "Replacement"]}, HOW_LONG],
    "cctv": [{"text": "What do you need?", "options": ["New cameras", "Camera repair", "DVR or recording", "WiFi or network"]}, HOME],
    "pumps": [{"text": "What happens when you switch it on?", "options": ["Nothing", "Runs, no water", "Trips or gets hot", "Need a new one"]},
              {"text": "Which pump is it?", "options": ["Donkey pump", "Pressure pump", "Submersible", "Not sure"]}, HOW_LONG],
    "geyser": [{"text": "Which type is it?", "options": ["Gas geyser", "Electric geyser", "Instant geyser", "Room heater"]},
               {"text": "What do you need?", "options": ["Repair", "Service", "New installation"]}, HOW_LONG],
    "generator": [{"text": "Does the engine start?", "options": ["Yes", "No", "Starts then stops"]},
                  {"text": "What fuel does it use?", "options": ["Petrol", "Gas", "Diesel"]}, HOW_LONG],
    "seepage": [{"text": "Where is the dampness?", "options": ["Roof", "Wall", "Bathroom", "Basement"]},
                {"text": "When does it get worse?", "options": ["When it rains", "All the time", "When water is used"]}],
    "pest": [{"text": "What did you see?", "options": ["Cockroaches or ants", "Termites", "Mosquitoes", "Rats or mice"]}, HOME],
}


def questions_for(slug: str | None) -> list[dict]:
    return QUESTIONS.get(slug or "", [HOME, HOW_LONG])

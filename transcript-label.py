#open transcript
#open label json

#order json

import json
from pprint import pprint

with open("Database/frame-labels.json") as f:
  data = json.load(f)

data_dict = data# json.loads(data)
print(len(data_dict))
data_sort = sorted(data_dict , key=lambda x: x['pts'])

pprint(data["pts": 1723.6])
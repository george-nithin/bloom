import re

with open('/Users/nithin/bloom/lib/features/insights/frag_insights.dart', 'r') as f:
    content = f.read()

# I will just write a python script to parse the file, extract the parsing logic,
# and insert the caching mechanism because doing this with multi_replace_file_content is prone to errors.

# 01_Time_Converter.py

def convert_minutes(minutes):
    hours = minutes // 60
    remaining_minutes = minutes % 60
    hour_text = "hr" if hours == 1 else "hrs"
    minute_text = "minute" if remaining_minutes == 1 else "minutes"
    return f"{hours} {hour_text} {remaining_minutes} {minute_text}"

print(convert_minutes(130))  
print(convert_minutes(110))  
print(convert_minutes(60))   



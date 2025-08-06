import pandas as pd
from icalendar import Calendar, Event
import datetime

def excel_to_ical(excel_file_path, ics_file_path, sheet_name=0):
    """
    Converts an Excel file containing event data to an iCalendar (.ics) file.

    Args:
        excel_file_path (str): Path to the input Excel file.
        ics_file_path (str): Path to the output iCalendar file.
        sheet_name (int or str): The sheet name or index to read from the Excel file.
    """
    try:
        # Read the Excel file into a pandas DataFrame
        df = pd.read_excel(excel_file_path, sheet_name=sheet_name)

        # Initialize an iCalendar Calendar object
        cal = Calendar()
        cal.add('prodid', '-//Your Organization//Calendar Events//EN')
        cal.add('version', '2.0')

        # Iterate through each row of the DataFrame and create iCalendar events
        for index, row in df.iterrows():
            event = Event()

            # Assuming your Excel columns are named 'Subject', 'Start Date', 'End Date', 'Description', 'Location'
            # Adjust these column names based on your Excel file's structure
            summary = row.get('Subject')
            start_date_str = row.get('Start Date')
            end_date_str = row.get('End Date')
            description = row.get('Description')
            location = row.get('Location')

            if summary and start_date_str:
                try:
                    # Convert date strings to datetime objects
                    # Adjust format as per your Excel date format (e.g., '%Y-%m-%d %H:%M:%S')
                    start_dt = pd.to_datetime(start_date_str)
                    if end_date_str:
                        end_dt = pd.to_datetime(end_date_str)
                    else:
                        end_dt = start_dt + datetime.timedelta(hours=1) # Default 1-hour event if no end date

                    event.add('summary', summary)
                    event.add('dtstart', start_dt)
                    event.add('dtend', end_dt)

                    if description:
                        event.add('description', description)
                    if location:
                        event.add('location', location)

                    cal.add_component(event)

                except ValueError as e:
                    print(f"Skipping row {index + 2} due to date parsing error: {e}")
            else:
                print(f"Skipping row {index + 2} due to missing 'Subject' or 'Start Date'.")

        # Write the iCalendar data to a .ics file
        with open(ics_file_path, 'wb') as f:
            f.write(cal.to_ical())

        print(f"Successfully converted '{excel_file_path}' to '{ics_file_path}'")

    except FileNotFoundError:
        print(f"Error: Excel file not found at '{excel_file_path}'")
    except Exception as e:
        print(f"An error occurred: {e}")

# Example usage:
if __name__ == "__main__":
    excel_file = 'events.xlsx'  # Replace with your Excel file name
    ical_file = 'calendar.ics'  # Desired output .ics file name
    excel_to_ical(excel_file, ical_file)

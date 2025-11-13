import datetime

class PayrollCalculator:
    def __init__(self, basic_salary=5000):
        self.basic_salary = basic_salary
        self.bonus = 150
        self.allowances = 6000
        self.tax_rate = 0.10  # 10%
        self.pension_rate = 0.07  # 7%
    
    def calculate_overtime(self, overtime_hours, hourly_rate):
        """Calculate overtime pay at 1.5x normal rate"""
        return overtime_hours * hourly_rate * 1.5
    
    def calculate_deductions(self):
        """Calculate all deductions"""
        tax = self.basic_salary * self.tax_rate
        pension = self.basic_salary * self.pension_rate
        return tax + pension
    
    def calculate_net_salary(self, overtime_hours=0, hourly_rate=0, other_deductions=0):
        """Calculate complete net salary"""
        # Calculate overtime if provided
        overtime_amount = self.calculate_overtime(overtime_hours, hourly_rate) if overtime_hours > 0 else 0
        
        # Total earnings
        total_earnings = self.basic_salary + self.bonus + self.allowances + overtime_amount
        
        # Total deductions
        total_deductions = self.calculate_deductions() + other_deductions
        
        # Net salary
        net_salary = total_earnings - total_deductions
        
        return {
            'basic_salary': self.basic_salary,
            'bonus': self.bonus,
            'allowances': self.allowances,
            'overtime_amount': overtime_amount,
            'total_earnings': total_earnings,
            'tax': self.basic_salary * self.tax_rate,
            'pension': self.basic_salary * self.pension_rate,
            'other_deductions': other_deductions,
            'total_deductions': total_deductions,
            'net_salary': net_salary
        }

class SMSNotifier:
    def send_salary_sms(self, phone_number, salary_data):
        """Send SMS to employer with salary details"""
        message = f"""
🔔 Payroll Alert
Basic: {salary_data['basic_salary']} Birr
Additions: {salary_data['bonus'] + salary_data['allowances'] + salary_data['overtime_amount']} Birr
Deductions: {salary_data['total_deductions']} Birr
Net Salary: {salary_data['net_salary']} Birr
Paid on: {datetime.datetime.now().strftime('%Y-%m-%d')}
Thank you! 🎉
        """
        # SMS sending logic here
        return f"SMS sent to {phone_number}: {message}"

# Test the system
if __name__ == "__main__":
    # Create payroll calculator
    payroll = PayrollCalculator()
    
    # Calculate salary with 5 overtime hours at 50 Birr/hour
    salary_data = payroll.calculate_net_salary(
        overtime_hours=5, 
        hourly_rate=50, 
        other_deductions=0
    )
    
    print("💰 Salary Calculation Results:")
    for key, value in salary_data.items():
        print(f"{key}: {value} Birr")
    
    # Send SMS notification
    sms = SMSNotifier()
    sms_result = sms.send_salary_sms("+251917331160", salary_data)
    print(f"\n📱 {sms_result}")
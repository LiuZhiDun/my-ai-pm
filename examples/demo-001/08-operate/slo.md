# SLO

- service: review-reminder
- sli_numerator: requests whose first review happened within 8 hours
- sli_denominator: requests receiving a reminder
- target: 0.9
- window: 28d

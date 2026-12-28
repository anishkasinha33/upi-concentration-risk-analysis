# Is UPI too big to fail?

Anishka Sinha, December 2026
Data: NPCI UPI ecosystem statistics. App data covers 24 months up to Oct 2026, bank data covers 24 months for 50 banks, total volume runs from Apr 2024 to Nov 2026.

## What I wanted to find out

UPI handles about 24.7 billion payments a month now. I wanted to know how much of that sits with a few apps and a few banks, what happens if one of them goes down, and what NPCI should do about the 30% cap on any one app's share. The cap deadline is 31 Dec 2026.

## My recommendation

NPCI should rework the cap instead of enforcing it on the deadline or pushing it back again. I would keep 30% as the target but bring it in step by step over 2 to 3 years, and add basic uptime and failover rules for the biggest apps and banks. The reason is in point 4 below: the cap on its own only reduces the damage of an outage by about a third, and it does nothing for failures at the bank end.

## What I found

1. UPI volume went from 13,304 million payments in Apr 2024 to 24,715 million in Nov 2026. That is about 86% more.
2. In Oct 2026 PhonePe had 45.3% of volume and Google Pay had 32.1%. Together that is 77.4%. Paytm is third with 8.0%. Both of the top two were over 30% in every one of the 24 months I have.
3. Their shares are falling, but slowly. PhonePe went from 48.4% (Nov 2024) to 45.3% (Oct 2026), roughly 1.6 points a year. If that carries on in a straight line it takes 9 to 10 years to get to 30%. Google Pay is dropping about 3 points a year and could be under 30% in about a year, so in practice the cap hits PhonePe.
4. I worked out what a 4 hour PhonePe outage would cost. Spread evenly over the day, about 61.7 million payments get stuck. If PhonePe was held at 30%, it would be about 40.8 million. That is 33.8% fewer, so about a third.
5. On the bank side, State Bank of India has the most failed payments by far, about 25.4 million a month. The next bank, India Post Payments Bank, has 4.9 million. SBI's technical decline rate is normally low (0.46% on average) but it hit 1.09% in Oct 2026. That is its worst month in the data and also the latest one. One month is not a trend, but I would watch it.
6. The weakest banks by technical decline rate are small. Looking only at banks with at least 10 months of data: Andhra Pragathi Grameena Bank (5.42%), Baroda U.P. Bank (3.62%) and NSDL Payments Bank (2.52%). Large private banks are very reliable, for example HDFC averages 0.04%.

## Enforce, delay or rework?

If NPCI enforces on 31 Dec, two apps have to give up share fast. People who want enforcement point out that the deadline has already been moved before. If NPCI delays again, there are reports from December 2026 that an extension is likely because of the uncertainty around payment fees. I have not seen that confirmed. Another delay with nothing new attached would just repeat the earlier ones, which is why I lean towards reworking it.

## Things to keep in mind

- The outage numbers assume payments are spread evenly through the day. Real traffic peaks, so a bad hour could be worse. I also ignored people retrying payments.
- I called a month "bad" when the technical decline rate is above 1%. That cut-off is my own choice.
- App shares use the total of the apps in my data as the base. This is about 0.3 points higher than shares measured against NPCI's own total.
- The 9 to 10 year figure is a straight-line guess. The step-down plan is my idea. The data does not prove it.

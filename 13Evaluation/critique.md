# Superstore Visualization: Critique and Revision

## Part 3: Critique of the first chart (superstore_v1.png)

### Where the AI departed from my specification

- **Labels I couldn't read.** My spec says every point gets its region name. The AI did add a label to every point, but in the middle of the chart APAC Oceania, LATAM Caribbean, EU South and US South are printed on top of each other and can't be read. In practice four regions had no usable label.
- **Clipped label.** Canada sits at 0% on the X axis, and its label ran off the left edge, so it reads "nada Canada".
- **Doubled names.** The AI built every label by pasting Market and Region together, so three regions read "Africa Africa", "Canada Canada" and "EMEA EMEA". My spec defined the sales region as a Market and Region pair but didn't say how to write the name when the two are the same, so this was partly my spec's fault.
- **Hue on the labels.** My spec gives color hue to market for the points only. The AI also colored the label text by market, and the yellow (APAC) and pink (US) text is hard to read on white.

### What the AI chose that I didn't ask for

- **Color scale:** ggplot's default hue palette. Canada and EMEA both came out green, and Africa and US are both pinkish red, so 7 markets were not easy to tell apart.
- **Transparency:** alpha = 0.8 on the points.
- **Theme:** theme_minimal (white background, light gridlines). I kept this.
- **Size scale:** scale_size_area with a max size of 12, so point area is proportional to sales. I kept this because it is the honest way to show a quantity with size.
- **Axis ranges:** set with coord_cartesian instead of scale limits, so no point gets dropped. I kept this.
- **Size legend breaks:** $400K, $800K, $1.2M and $1.6M. None of them is close to Canada's $67K, so the smallest point has no matching key.
- **A sanity check:** stopifnot() stops the script if there aren't exactly 18 regions. I kept this.

### Does each component have a legend?

Yes. Market has a color legend and total sales has a size legend. Sales region is labeled directly on the points, and the two quantities have titled axes formatted as percents. The region legend was the weak one, because four labels were unreadable.

### Does the chart answer the question at a glance?

Only partly. The points do drift from the upper left to the lower right, which is the "yes" I described in my sketch. But your eye goes to the cluttered middle first, and the title only names the topic, so the reader has to work out the answer.

## Part 4: Revision (superstore.R, superstore.png)

I sent one more prompt (Prompt 2 in the prompt log). What I changed and why:

| Change | Why |
|---|---|
| Labels placed with ggrepel, with thin leader lines | So all 18 region names can be read |
| Name shown once when Market and Region match (Africa, Canada, EMEA) | Removes "Africa Africa" and the like |
| Canada label kept inside the chart | It was clipped at the left edge |
| Label text in dark gray, points still colored by market | Yellow and pink text was hard to read |
| ColorBrewer Dark2 palette for market | The default palette made Canada and EMEA look the same |
| Gray linear trend line, no confidence band, every region weighted equally | Not in my original spec. I added it because my question is about a relationship, and the line makes the downward slope readable at a glance. Each region counts once because each region is one case in the question. |
| Subtitle that states the answer | The title names the topic; the subtitle tells the reader what the chart shows |

### Result

The revised chart answers the question at a glance. Regions that sell more at deep discounts have lower profit margins. Across the 18 regions the correlation is about -0.81, and the fitted line drops about 4.5 points of margin for every 10 points more of sales at deep discount. The pattern isn't only the two extreme regions: without Canada and APAC Southeast Asia the correlation is still about -0.70.

### What is still not perfect

- APAC Oceania and LATAM Caribbean have almost the same values (about 16% and 11%), so the small Caribbean point sits on top of the Oceania point.
- The trend line runs through the "APAC Southeast Asia" label.
- The size legend still starts at $400K, above Canada's $67K.

None of these change the answer, so I stopped after one revision.

# Lecture 11: Tire Stud Detector (Lab 9)

## Results

![Studded result](figures/result_studded_tire.png)
![Summer result](figures/result_summer_tire.png)

| Image | Studs detected | Density (per 10⁴ tire px) | Decision |
|---|---:|---:|---|
| `studded_tire.jpeg` | 36 | 2.22 | **STUDDED TIRE** |
| `summer_tire.jpg` | 5 | 0.60 | **NON-STUDDED TIRE** |

Both tires are classified correctly, with a wide margin (36 vs 5, threshold 10).

## Pipeline (`tire_stud_detector.m`)

1. **Read & resize (×0.5):** smaller images are faster, and a stud is still a few pixels wide.
2. **Grayscale:** studs differ from rubber in brightness, not colour.
3. **Tire mask:** the tire is darker than the white background (`gray < 0.6`).
   Holes are filled and only the largest object is kept. The mask is shrunk a
   little so the shiny tire outline is not searched.
4. **Candidate studs:** the white top-hat finds small spots that are brighter
   than the rubber around them (middle panel). A plain brightness threshold fails
   because tread highlights are as bright as the studs.
5. **Connected components:** each white blob is measured (`regionprops`).
6. **Filter:** a blob counts as a stud only if it is small (4–120 px), round
   (circularity ≥ 0.72, eccentricity ≤ 0.85) and has a bright metal core (peak ≥ 0.62).
   The brightness test is what rejects the tread highlights on the summer tire.
7. **Decision:** more than 10 studs → STUDDED.
8. **Display:** original | candidate mask | accepted studs outlined in red.

## Limitations

- The count is a lower bound: smaller, greyer studs in the upper rows (farther
  away) are missed. For a yes/no decision the margin is still large.
- The thresholds are tuned for these two photos (white background, same
  distance). Other photos would need retuning.
- Two images are not a real test. A labelled set of tire photos would be needed.

## AI Usage

AI was used to check the code, run it, and review the results.

# 2023 Advent Of Code Lessons Learned

## Overlapping Strings

Day 1 part 2 really messed me up with the overlapping strings such as `sevenine`.

I tried everything I could to tame this beast using my normal regex approaches.
However, I was still getting the answer wrong. I don't feel the righteous zeal
to not look up help similar to planing a Zelda game. The advice the really loved
was someone saying that you don't have to handle the word overlap at all. You
can just take a scan from the left and then from the right.

This brought me my first use of the dotnet RegexOptions.RightToLeft, I've never
used it before but it worked. Easier than reversing the string and regex patterns.

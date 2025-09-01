There is a blender and there are smoothie ingredients. There is a specific smoothie that is made   
dependent on the ingredients put into the blender. A lot of conversation goes on about "doing the
correct stuff" to make the smoothie taste good but the stuff people are referencing hardly has to
do with the ingredients that go into the blender and the decisions of the people making choices
about what to and what not to put into the blender. So I would rather just skip the conversation
and just look at the ingredient committee who decides what ingredients do and do not go into the 
blender. There is a committee of a few hundred people who decide what go into the smoothie and three
of them are suppose to be inpart beholden to my wishes and take them into account the other people 
on the committee need not consider my opinion. I want the smoothie to taste good, I also at the very 
least want the committee memebers to advocate for and vote for the ingredients they said they were 
going to advocate and vote for before they got on the committee. 

If I am going to pay attention to the smoothie making, which most people do and I think it is a good
thing to do as a citizen. I want to pay attention to things that are causal on what goes into the 
smoothie so I want to pay attention to the council meetings and especialy pay attention to the 
the committee members who are in part beholden to my wishes. 

My Current (mis)Understanding of the House of Repressentatives: 
(LLMs are next to useless for resolving these missunderstanding - so bloated and inexact 
 (it is like they do not understand how to bring closure to my uncertanty))
 - They produce Hearings videos which have the video, and other documents associated
 - They produce Markup Meetings (discuss a bill/act what to add-subtract-edit) produce a video,
   full act, act summary, roll call votes
 - They congress, committies, sub committies, and individual reps all also produce statements
   press releases, I am not totally sure what or where they are standardly released
 - It also seems that individual make speaches on the house floor. 
 - I am not certain what any single congressman's activity in the house is
 - 



From Appropriations YT - PL Hearings FY26
 - RM Subcommittee Homeland Security 
      (36 vid_id = "QKhi_XefYdA" , !41)
 -    Subcommittee Defense Subcommittee 
      (3 vid_id = "1kWjd05DTWc" title = "", !64)
 -    Subcommittee Military Construction, Veterans Affairs, and Related Agencies
      (!16, 18 vid_id = "MNnCimHFDAU" title = "Budget-Hearing-US-Department-of-Veterans-Affairs", !47 , !58)


Once I have the data and info on them then I can learn things about them like
- thier stance on a vector of issues
- if they speak on the floor about what they advocate for
- if thier votes align with what they said they were going to do
- if thier speeches and press releases align with policy advocation
- What the releative amounts of conversation in markup meetings are
- How the releative activities of congress compare to the top news stories

Both these scripts
 - frame_extractor_script.sh - very robust 
   - ./frame_extractor_script.sh lQnpl1K8dVY 01:02:00 01:20:00 0.7 ./Database/frames-test-3
   - ./frame_extractor_script.sh lQnpl1K8dVY ./Database/frames 01:20:00 01:29:00
     - this is prob way to go
 - get_frames_simple.sh
   - i do not know off top of my head command line args look at claude "i love ffmpeg" chart


# Vision

Politics is filled with noise — commentary, spin, and surface-level takes. Instead of chasing that noise, I want to build a system that tracks **only the primary sources of my congressman Henry Cuellar’s (TX-28) activity**. Primary sources have denser informational value because:

* They can inform direct constituent action (pushing on my congressman, organizing movements).
* They allow comparison between **what he says and what he does**.
* They create a ground-truth record that isn’t filtered through media or partisan framing.

This system should become a **pillar of solid information**, providing clarity and grounding for deeper political thought and potential organizing. I don’t yet know the full scope of secondary uses (advocacy, research, or political engagement), but I want a foundation that is rigorous and expandable.

---

# To-Do List

### **1. Define Core Sources**

* **Congressional Record** (floor speeches, debate transcripts).
* **Voting Record** (house, committee, Subcommittee)
* **Committee Hearings & Markups** (especially Appropriations Committee).
* **Bills Sponsored/Co-Sponsored** (from congress.gov).
* **Press Releases / Newsletters** (Cuellar’s official House website).
* **Social Media** (Twitter/X, Facebook, YouTube).
* **Local Media Coverage** (major TX-28 outlets).

### **2. Map Data Access Methods**

* Congressional Record → Search API/scraper.
* Committee Hearings → govinfo.gov, appropriations.house.gov transcripts/videos.
* Bills → congress.gov API.
* Press Releases → RSS feed or website scraper.
* Social Media → Twitter API, Facebook/YouTube scraping.
* Local Media → Google News alerts, RSS, or custom scraper.

### **3. Build Aggregation Pipeline**

* Weekly automated pull of all new content.
* Store raw data in structured format (JSON or SQLite).
* Tag/organize by source, topic, and type (speech, press release, bill action, etc.).

### **4. LLM Preprocessing**

* Summarize floor speeches and hearings.
* Extract direct Cuellar quotes.
* Highlight positions, stances, and constituency mentions.
* Compare stances across sources (e.g., press release vs. floor speech).

### **5. Presentation Layer**

* **Weekly Digest Email** with modular panels:

  * 🏛 Floor Speeches
  * 📢 Press Releases
  * 📊 Committee Work
  * 📰 Local Media Mentions
  * 📱 Social Media
* Flexible formatting for expansion (charts, cross-source comparisons).
* Option to host a dashboard (Notion, Airtable, or custom web app).

### **6. Iteration & Expansion**

* Add constituency-focused analysis (e.g., TX-28 economic issues vs. Cuellar’s statements).
* Integrate lobbying data or campaign finance.
* Build historical dataset to track changes over time.
* Explore integrations with visualization tools.

---

# Guiding Principle

The goal is not to capture every piece of noise but to establish a **clear, reliable, ground-truth record** of Cuellar’s official words and actions. From this, deeper insights and accountability projects can emerge.

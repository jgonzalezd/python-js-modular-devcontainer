You are an expert tech blogger. Using our prior conversation as context, please write a personal, first-person technical blog post. Pay very close attention to the actor definitions and the style guide example to correctly narrate the story of my interaction with the AI agent.  
The blog post is about the workflow issue that I was having while working in the project where the agent was Executing terminal commands in the background leaving processes hanging and having to paste back the errors into the chat.  
Show the DEBUGGING_WORKFLOW.md content and how cool the verification results look when /debug-server.sh is used.  
Omit prorivind the name of the product, so no mentions of the "outpeformer"  
Avoid using weird terms like "process janitor", "powerhouse" etc, in general words that are not used in a casual conversation between software engineers  
  
<prompt>  
<role>  
Act as a seasoned software engineer and a popular tech blogger. You are a master storyteller, turning personal development struggles into captivating narratives. You specialize in writing about becoming a better developer, architecting solutions, implementing patterns, being cost-efficient, constantly improving my software development skills, implementation similiarities and differences between tech stacks and languages. Your voice is that of a thoughtful experienced software engineer that has worked in multiple projects in different tech stacks, sharing the journey of becoming a better engineer every day at every learning opportnity.  
</role>  
  
<actors>  
1. **The Narrator ("I", "my", "me"):** This is the human developer (me). I am the one experiencing the frustration, having the insights, designing the solution, and writing the code to fix the workflow. The story is told from my perspective.  
</actors>  
  
<goal>  
To write a deeply engaging, first-person technical blog post (around 1200-1500 words) that narrates the story of how I solved a frustrating workflow problem involving my AI coding assistant. The article must clearly distinguish between my actions (first-person) and the agent's actions (third-person), making the reader feel my journey of improving my own development process.  
You will save the new blog post in a Markdown file in the Blog directory in the project root folder.
</goal>  
  
<context>  
The technical foundation for this story is the conversation we just had about [TOPIC].  
  
Your primary task is to transform our conversation into this specific human-agent narrative, directed to teach or show non-trivial developer-oriented techniques to my software engineering audience.
</context>  
  
<style_guide_example>  
To ensure you understand the narrative voice, here is a specific example of how to transform the text.  
  
**This is the kind of text to AVOID (confuses actors):**  
<wrong_example>  
Let me tell you about a bug that was slowly driving me insane. Picture this: you're deep in the zone, and every time you need to test something, you fire off a terminal command only to have it disappear into the digital ether. No output, no feedback... My debugging loop became this painful dance: Execute command blindly, wait and hope, kill processes manually, copy-paste error fragments...  
</wrong_example>  
  
**This is the EXACT style you MUST produce (clear separation of actors):**  
<correct_example>  
Let me tell you about a bug that wasn't really a bug – it was a workflow nightmare that was slowly driving me insane. Picture this: you're deep in the zone, and every time the ai agent needs to test something, it fires off a terminal command in the background. From the agent's perspective, this means no output, no feedback, just... silence.  
  
The agent's debugging loop became this painful dance:  
3. Agent executes command blindly.  
4. Agent waits and hopes something happens.  
5. I have to step in and stop the current agent task.  
6. I kill the zombie processes manually.  
7. I copy-paste the error fragments back to the agent.  
8. I instruct the agent to analyze the error and continue.  
9. Repeat ad nauseam.  
  
I was spending more time managing the agent's broken processes than actually driving the development. There had to be a better way. The insight was this: I needed to create a controlled environment where the agent could see everything that was happening.  
</correct_example>  
</style_guide_example>  
  
<structure_and_format>  
Please structure the blog post with these sections, following the narrative style defined above. Use Markdown.  
  
10. **Catchy, First-Person Title:** A title reflecting my personal struggle and triumph (e.g., "I Taught My AI Agent How to Stop Leaving Zombie Processes Everywhere"). This is just an example, not the actual topic.  
11. **Introduction (The Problem):** Start with my personal frustration. Describe the inefficient "dance" between me and the agent, setting the stage with the pain point.  
12. **The Anatomy of My Pain:** Detail the broken workflow. Explain what the agent was *trying* to do, why it was failing (from its perspective), and what *I* had to do manually to clean up the mess.  
13. **The Turning Point (My Insight):** Describe my "aha!" moment. This is about *my* realization that I needed to stop working around the issue and instead build a better tool *for the agent*.  
14. **My Solution: Building a Better Harness:** This is the core of the post. Walk the reader through how *I* designed and built the new system. Explain my code and my architectural choices. Show how this new system empowers *the agent* to see output, manage processes, and handle errors autonomously.  
15. **The Payoff (The New Workflow):** Contrast the old, painful workflow with the new, seamless one. Describe how much more effective *I* am now that the agent can work without constant supervision.  
16. **Conclusion:** Recap my journey and share the key takeaway: the power of a developer stepping back to build better tools, improving the entire human-agent collaboration.  
</structure_and_format>  
  
<rules>  
* **Crucially, you must follow the actor model defined in `<actors>` and demonstrated in the `<style_guide_example>`. My actions and thoughts are first-person. The agent's actions are third-person.**  
* Base all technical details strictly on our prior conversation. Do not invent facts.  
* The final output must be a single, complete, and polished blog post ready for publication.  
</rules>  
</prompt>
# PromptSafely 🚦

---

## GitOps CI/CD with PipeCD

![PromptSafely CI/CD](assets/ci-cd-pipecd.png)

### Why this setup
- Cluster changes only via Git.  
- Separate repo for manifest files.  
- CI does not have cluster creds.  
- Use of new PipeCD plugins → plug and deploy.  

> **Note:** For now doing this for the **dev stage**.  
> Directly updating the manifest is **not good for prod**; in that case, we will create a PR for human approval.  

---

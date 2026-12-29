const {test}=require("node:test");const a=require("node:assert");const {slug}=require("../dist/index.js");test("slug",()=>{a.equal(slug("Hello World!"),"hello-world");});

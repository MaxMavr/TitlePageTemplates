\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{mephi}[2026/12/16 MEPhI title pages and assignments]
\LoadClass[12pt,a4paper]{article}
\input{assets/style}

\ExplSyntaxOn

\input{assets/mephi-fields}

\tl_new:N \g__mephi_template_tl
\tl_new:N \g__mephi_rows_tl
\tl_new:N \g__mephi_sources_tl
\tl_new:N \l__mephi_work_tl
\tl_new:N \l__mephi_report_tl
\tl_new:N \l__mephi_deadline_tl
\tl_new:N \l__mephi_completion_tl
\int_new:N \g__mephi_section_int
\int_new:N \g__mephi_row_int
\bool_new:N \l__mephi_in_workplan_bool

\msg_new:nnn { mephi } { unknown-template }
    { Шаблон~«#1»~недоступен.~Выберите~general~или~nir-task. }
\msg_new:nnn { mephi } { missing-template }
    { Укажите~шаблон~командой~\token_to_str:N \template~перед~выводом~формы. }
\msg_new:nnn { mephi } { assignment-only }
    { Окружение~«#1»~доступно~для~шаблона~nir-task. }
\msg_new:nnn { mephi } { workplan-only }
    { Команда~#1~доступна~внутри~окружения~workplan. }
\msg_new:nnn { mephi } { too-many-pages }
    { Задание~занимает~#1~стр.,~допустимо~не~более~2~стр. }
\NewDocumentCommand \template { m }
{
    \str_case:nnF {#1}
    {
        {general}  { \tl_gset:Nn \g__mephi_template_tl {general} }
        {nir-task} { \tl_gset:Nn \g__mephi_template_tl {nir/task} }
    }
    { \msg_fatal:nnn { mephi } { unknown-template } {#1} }
}
\NewDocumentCommand \worktype   { m } { \__mephi_set_text:Nn   \WorkType       {#1} }
\NewDocumentCommand \topic      { m } { \__mephi_set_text:Nn   \WorkTitle      {#1} }
\NewDocumentCommand \subtitle   { m } { \__mephi_set_text:Nn   \WorkSubtitle   {#1} }
\NewDocumentCommand \variant    { m } { \TitlePageData { variant = {#1} } }
\NewDocumentCommand \student    { m } { \__mephi_set_person:Nn \StudentName    {#1} }
\NewDocumentCommand \group      { m } { \__mephi_set_group:Nn  \StudentGroup   {#1} }
\NewDocumentCommand \teacher    { m } { \__mephi_set_person:Nn \TeacherName    {#1} }
\NewDocumentCommand \workyear   { m } { \__mephi_set_year:Nn   \WorkYear       {#1} }
\NewDocumentCommand \supervisor { m } { \__mephi_set_person:Nn \SupervisorName {#1} }
\NewDocumentCommand \udc        { m } { \__mephi_set_udc:Nn    \UDCNumber      {#1} }

\NewDocumentCommand \institute  { m } { \__mephi_set_text:Nn \Institute  {#1} }
\NewDocumentCommand \department { m } { \__mephi_set_text:Nn \Department {#1} }
\NewDocumentCommand \program    { m } { \__mephi_set_text:Nn \Program    {#1} }
\NewDocumentCommand \city       { m } { \__mephi_set_text:Nn \WorkCity   {#1} }
\NewDocumentCommand \logo { m }
    { \__mephi_set_path:Nnn \TitleLogoPath {логотипа} {#1} }

\NewDocumentCommand \issuedate { m }
    { \__mephi_set_date:Nnn \TaskIssueDate {Задание~выдано} {#1} }

\cs_new_protected:Npn \__mephi_require_assignment:n #1
{
    \tl_if_eq:NnF \g__mephi_template_tl {nir/task}
        { \msg_fatal:nnn { mephi } { assignment-only } {#1} }
}

\cs_new_protected:Npn \__mephi_require_workplan:N #1
{
    \bool_if:NF \l__mephi_in_workplan_bool
        { \msg_fatal:nnn { mephi } { workplan-only } { \token_to_str:N #1 } }
}

\NewDocumentEnvironment { workplan } {}
{
    \__mephi_require_assignment:n {workplan}
    \bool_set_true:N \l__mephi_in_workplan_bool
    \ignorespaces
}
{ \ignorespacesafterend }

\NewDocumentCommand \worksection { m }
{
    \__mephi_require_workplan:N \worksection
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    % Если план начался с отдельных работ, нумерация разделов продолжает их.
    \int_compare:nNnT { \g__mephi_section_int } = {0}
        { \int_gset_eq:NN \g__mephi_section_int \g__mephi_row_int }
    \int_gincr:N \g__mephi_section_int
    \int_gzero:N \g__mephi_row_int
    \tl_gput_right:Ne \g__mephi_rows_tl
    {
        \exp_not:N \TaskGroup { \int_use:N \g__mephi_section_int . }
        { \exp_not:N \textbf { \exp_not:V \l__mephi_work_tl } }
    }
    \ignorespaces
}

\NewDocumentCommand \work { +m +m m O{} }
{
    \__mephi_require_workplan:N \work
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    \__mephi_set_text:Nn \l__mephi_report_tl {#2}
    \__mephi_set_date:Nnn \l__mephi_deadline_tl {Срок} {#3}
    \__mephi_set_date:Nnn \l__mephi_completion_tl {Дата~выполнения} {#4}
    \int_gincr:N \g__mephi_row_int
    \tl_gput_right:Ne \g__mephi_rows_tl
    {
        \exp_not:N \TaskRow
        {
            \int_compare:nNnT { \g__mephi_section_int } > {0}
                { \int_use:N \g__mephi_section_int . }
            \int_use:N \g__mephi_row_int .
        }
        { \exp_not:V \l__mephi_work_tl }
        { \exp_not:V \l__mephi_report_tl }
        { \exp_not:V \l__mephi_deadline_tl }
        { \exp_not:V \l__mephi_completion_tl }
    }
    \ignorespaces
}

% Сам список печатает макет. Здесь сохраняются только его пункты.
\NewDocumentEnvironment { sources } { +b }
{
    \__mephi_require_assignment:n {sources}
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    \tl_gput_right:NV \g__mephi_sources_tl \l__mephi_work_tl
}
{ \ignorespacesafterend }

\NewDocumentCommand \printform {}
{
    \tl_if_empty:NT \g__mephi_template_tl
        { \msg_fatal:nn { mephi } { missing-template } }
    \tl_if_empty:NF \g__mephi_rows_tl
        { \exp_args:Ne \TaskData { rows = { \exp_not:V \g__mephi_rows_tl } } }
    \exp_args:Ne \TaskData { literature = { \exp_not:V \g__mephi_sources_tl } }
    \file_input:n { templates/\g__mephi_template_tl.tex }
    \tl_if_eq:NnT \g__mephi_template_tl {nir/task}
    {
        \clearpage
        \int_compare:nNnT { \ReadonlyShipoutCounter } > {2}
            {
                \msg_warning:nne { mephi } { too-many-pages }
                    { \int_eval:n { \ReadonlyShipoutCounter } }
            }
    }
}

\cs_new_eq:NN \makeform \printform

\ExplSyntaxOff

\InputIfFileExists{profile.tex}{}{}

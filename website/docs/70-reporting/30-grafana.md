---
sidebar_label: Grafana
title: Grafana
description: Overview of using Grafana to build time-series dashboards from Robot Framework results stored in a database.
tags: [reporting, grafana]
content_type: how-to
status: draft
applicable_versions: version-independent
---
import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

This page is for teams that already store Robot Framework results in a time-series or SQL database (via TestArchiver, DBbot, or a similar exporter) and want to build custom, long-term trend dashboards on top of that data. Choose Grafana when you need dashboards alongside your existing infrastructure metrics, rather than a standalone, self-contained HTML report.

:::note[Page status]
This page is a stub: a bare link and two example blog posts, one of which (the embedded dashboard image below) points to `cognitiveqe.com`, a domain that has since moved to a private blog and is no longer reachable. The links are kept here for reference in case the maintainers restore or replace them, but readers should not expect them to load.
:::

Grafana can be used to visualize test results in a dashboard.  
https://grafana.com/grafana/dashboards/11541-robot-framework-grafana-dashboard-part-1/

Images
![Grafana Dashboard](https://cognitiveqe.com/wp-content/uploads/2019/12/Robot_Framework_Granfana_Dashboard_Final.png)

Example with Robot Framework Testarchiver, PostgreSQL and Grafana  
https://cognitiveqe.com/robot-framework-test-results-in-grafana-postgresql/

Example with Robot Framework DBbot, MySQL and Grafana  
https://cognitiveqe.com/robot-framework-grafana-dashboard/

Blog post about Robot Framework, Jenkins Plugin, InfluxDB and Grafana
https://www.eficode.com/blog/rf-jenkins-grafana

## Where to go next

Comparing reporting options? See [Robot Framework Dashboard](/docs/reporting/robot_framework_dashboard) for a self-contained multi-run dashboard that needs no external database or Grafana setup, or [Report Portal](/docs/reporting/report_portal) and [Allure](/docs/reporting/allure) for other approaches.
*** Variables ***
${APP_ID}         com.example.pocketnotes.test
${API_URL}        https://api.test.pocketnotes.example
&{API_HEADERS}    Authorization=Bearer %{PN_TEST_TOKEN}
${USERNAME}       demo
${PASSWORD}       %{PN_TEST_PASSWORD}

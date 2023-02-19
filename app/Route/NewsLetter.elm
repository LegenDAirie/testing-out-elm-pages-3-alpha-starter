module Route.NewsLetter exposing (ActionData, Data, route, RouteParams, Msg, Model)

{-|

@docs ActionData, Data, route, RouteParams, Msg, Model

-}

import BackendTask
import Debug
import Dict
import Effect
import ErrorPage
import FatalError
import Form
import Form.Field
import Form.FieldView
import Form.Validation
import Head
import Html
import Html.Attributes
import Pages.Msg
import Pages.PageUrl
import Pages.Script
import Path
import Platform.Sub
import Result
import RouteBuilder
import Server.Request
import Server.Response
import Shared
import View


type alias Model =
    {}


type alias Msg =
    ()


type alias RouteParams =
    {}


route : RouteBuilder.StatefulRoute RouteParams Data ActionData Model Msg
route =
    RouteBuilder.serverRender
        { data = data
        , action = action
        , head = head
        }
        |> RouteBuilder.buildNoState { view = view }


type alias Data =
    {}


type alias ActionData =
    { errors : Form.Response String }


data :
    RouteParams
    ->
        Server.Request.Parser
            (BackendTask.BackendTask
                FatalError.FatalError
                (Server.Response.Response Data ErrorPage.ErrorPage)
            )
data routeParams =
    Server.Response.render {}
        |> BackendTask.succeed
        |> Server.Request.succeed


head : RouteBuilder.StaticPayload Data ActionData RouteParams -> List Head.Tag
head app =
    []


view :
    Maybe Pages.PageUrl.PageUrl
    -> Shared.Model
    -> RouteBuilder.StaticPayload Data ActionData RouteParams
    -> View.View (Pages.Msg.Msg Msg)
view maybeUrl sharedModel app =
    { title = "NewsLetter"
    , body =
        [ Html.h2 [] [ Html.text "Subscribe!" ]
        , Html.text "Don't miss any of the action!"
        , Form.renderHtml
            []
            (\renderHtmlUnpack -> Just renderHtmlUnpack.errors)
            app
            ()
            (Form.toDynamicTransition "form" form)
        ]
    }


action :
    RouteParams
    ->
        Server.Request.Parser
            (BackendTask.BackendTask
                FatalError.FatalError
                (Server.Response.Response ActionData ErrorPage.ErrorPage)
            )
action routeParams =
    Server.Request.formData formHandlers
        |> Server.Request.map formDataToResponse


formDataToResponse :
    ( Form.Response String
    , Result
        { fields : List ( String, String )
        , errors : Dict.Dict String (List String)
        , clientErrors : Dict.Dict String (List String)
        }
        Action
    )
    ->
        BackendTask.BackendTask
            FatalError.FatalError
            (Server.Response.Response ActionData ErrorPage.ErrorPage)
formDataToResponse ( fatalError, parsedForm ) =
    Debug.toString parsedForm
        |> Pages.Script.log
        |> BackendTask.map (\_ -> Server.Response.render { errors = fatalError })


errorsView :
    Form.Errors String
    -> Form.Validation.Field String parsed kind
    -> Html.Html (Pages.Msg.Msg Msg)
errorsView errors field =
    if List.isEmpty (Form.errorsForField field errors) then
        Html.div [] []

    else
        Html.div
            []
            [ Html.ul
                []
                (List.map
                    (\error ->
                        Html.li
                            [ Html.Attributes.style "color" "red" ]
                            [ Html.text error ]
                    )
                    (Form.errorsForField field errors)
                )
            ]


form : Form.HtmlForm String ParsedForm input Msg
form =
    Form.field
        "email"
        (Form.Field.required "Required" Form.Field.text)
        (Form.init
            (\email ->
                { combine =
                    Form.Validation.andMap
                        email
                        (Form.Validation.succeed ParsedForm)
                , view =
                    \formState ->
                        let
                            fieldView label field =
                                Html.div
                                    []
                                    [ Html.label
                                        []
                                        [ Html.text (label ++ " ")
                                        , Form.FieldView.input [] field
                                        , errorsView formState.errors field
                                        ]
                                    ]
                        in
                        [ fieldView "email" email
                        , if formState.isTransitioning then
                            Html.button
                                [ Html.Attributes.disabled True ]
                                [ Html.text "Submitting..." ]

                          else
                            Html.button [] [ Html.text "Submit" ]
                        ]
                }
            )
        )


type Action
    = Action ParsedForm


formHandlers : Form.ServerForms String Action
formHandlers =
    Form.initCombined Action form


type alias ParsedForm =
    { email : String }

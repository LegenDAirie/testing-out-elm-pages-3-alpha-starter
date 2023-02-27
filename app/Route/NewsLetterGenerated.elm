module Route.NewsLetterGenerated exposing (ActionData, Data, route, RouteParams, Msg, Model)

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


type Msg
    = NoOp


type alias RouteParams =
    {}


route : RouteBuilder.StatefulRoute RouteParams Data ActionData Model Msg
route =
    RouteBuilder.buildWithLocalState
        { view = view
        , init = init
        , update = update
        , subscriptions = subscriptions
        }
        (RouteBuilder.serverRender { data = data, action = action, head = head })


init :
    Maybe Pages.PageUrl.PageUrl
    -> Shared.Model
    -> RouteBuilder.StaticPayload Data ActionData RouteParams
    -> ( Model, Effect.Effect Msg )
init pageUrl sharedModel app =
    ( {}, Effect.none )


update :
    Pages.PageUrl.PageUrl
    -> Shared.Model
    -> RouteBuilder.StaticPayload Data ActionData RouteParams
    -> Msg
    -> Model
    -> ( Model, Effect.Effect msg )
update pageUrl sharedModel app msg model =
    case msg of
        NoOp ->
            ( model, Effect.none )


subscriptions :
    Maybe Pages.PageUrl.PageUrl
    -> RouteParams
    -> Path.Path
    -> Shared.Model
    -> Model
    -> Sub Msg
subscriptions maybePageUrl routeParams path sharedModel model =
    Platform.Sub.none


type alias Data =
    {}


type alias ActionData =
    { errors : Form.Response String }


data :
    RouteParams
    -> Server.Request.Parser (BackendTask.BackendTask FatalError.FatalError (Server.Response.Response Data ErrorPage.ErrorPage))
data routeParams =
    Server.Request.succeed (BackendTask.succeed (Server.Response.render {}))


head : RouteBuilder.StaticPayload Data ActionData RouteParams -> List Head.Tag
head app =
    []


view :
    Maybe Pages.PageUrl.PageUrl
    -> Shared.Model
    -> Model
    -> RouteBuilder.StaticPayload Data ActionData RouteParams
    -> View.View (Pages.Msg.Msg Msg)
view maybeUrl sharedModel model app =
    { title = "NewsLetterGenerated"
    , body =
        [ Html.h2 [] [ Html.text "Form" ]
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
    -> Server.Request.Parser (BackendTask.BackendTask FatalError.FatalError (Server.Response.Response ActionData ErrorPage.ErrorPage))
action routeParams =
    Server.Request.map
        (\formData ->
            case formData of
                ( response_1_0_1_0_0, parsedForm_1_1_0_1_0_0 ) ->
                    BackendTask.map
                        (\_ ->
                            Server.Response.render
                                { errors = response_1_0_1_0_0 }
                        )
                        (Pages.Script.log
                            (Debug.toString parsedForm_1_1_0_1_0_0)
                        )
        )
        (Server.Request.formData formHandlers)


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
                    Form.Validation.succeed ParsedForm
                        |> Form.Validation.andMap email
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
